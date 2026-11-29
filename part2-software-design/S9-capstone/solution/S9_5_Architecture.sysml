package ParcelHubCapstoneSolutionArchitecture {
    doc
    /* Reference solution for the capstone, step 3: the components.
     * The locker decides that a parcel is unsafe, so the rule works offline.
     */

    private import ScalarValues::*;
    private import ParcelHubFoundation::*;
    private import ParcelHubInterfaces::Ports::*;
    private import ParcelHubInterfaces::Interfaces::*;
    private import ParcelHubLogicalArchitecture::*;
    private import ParcelHubLogicalArchitecture::LockerSoftware::*;
    private import ParcelHubLogicalArchitecture::CloudServices::*;
    private import ParcelHubCapstoneSolutionInterfaces::Ports::*;
    private import ParcelHubCapstoneSolutionInterfaces::Interfaces::*;
    private import ParcelHubCapstoneSolutionBehaviour::*;

    // ------------------------------------------------------------------
    // Locker
    // ------------------------------------------------------------------
    part def ChilledCompartmentController {
        doc /* The chilled parcel in one compartment. It exists from the deposit until the parcel leaves. */
        attribute compartmentNumber : Integer;
        attribute bookingId : String;
        attribute outOfRangeLimit :> ISQ::duration;
        ref port codeBlocking : CodeBlockingPort;
        ref port reports : ColdChainReportPort;

        exhibit state lifecycle : ChilledParcelLifecycle {
            attribute :>> bookingId = ChilledCompartmentController::bookingId;
            attribute :>> outOfRangeLimit = ChilledCompartmentController::outOfRangeLimit;
            ref port :>> codeBlocking = ChilledCompartmentController::codeBlocking;
            ref port :>> reports = ChilledCompartmentController::reports;
        }
    }

    part def TemperatureMonitor specializes Component {
        @SoftwareComponent { kind = ComponentKind::firmware; technology = "Rust"; owningTeam = "Edge"; }
        doc
        /* Reads the sensor of each chilled compartment and applies the 15-minute rule.
         * The temperatures are estimates of what the cooling unit holds. TC-09 measures them.
         */
        port sensors : ~TemperatureSensorPort [0..*];
        port codeBlocking : CodeBlockingPort;
        port reports : ColdChainReportPort;

        attribute coldestTemperature :> ISQ::thermodynamicTemperature default 276.15 [SI::K];
        attribute warmestTemperature :> ISQ::thermodynamicTemperature default 280.15 [SI::K];
        attribute samplingInterval :> ISQ::duration default 30 [SI::s];
        attribute outOfRangeLimit :> ISQ::duration default 14 [SI::minute];

        // Estimate: a breach can start one sampling interval before the reading that shows it.
        attribute unsafeAfter :> ISQ::duration = outOfRangeLimit + samplingInterval;

        attribute :>> processingTime = 0.05 [SI::s];
        attribute :>> memoryFootprintMiB = 12;

        part chilledCompartments : ChilledCompartmentController [0..*] {
            attribute :>> outOfRangeLimit = TemperatureMonitor::outOfRangeLimit;
            ref port :>> codeBlocking = TemperatureMonitor::codeBlocking;
            ref port :>> reports = TemperatureMonitor::reports;
        }

        // One check for each sensor, in each sampling interval
        perform action checkTemperature : CheckTemperature [0..*] {
            ref port :>> sensor = sensors;
            attribute :>> lowest = 275.15 [SI::K];
            attribute :>> highest = 281.15 [SI::K];
        }
    }

    part def CachedCode {
        doc /* One code in the cache. A BlockCode for another booking does not change it. */
        attribute bookingId : String;
        ref port codeBlocking : ~CodeBlockingPort;

        exhibit state lifecycle : CachedCodeLifecycle {
            attribute :>> bookingId = CachedCode::bookingId;
            ref port :>> codeBlocking = CachedCode::codeBlocking;
        }
    }

    part def ChilledCodeCache specializes CodeCache {
        @SoftwareComponent { kind = ComponentKind::dataStore; technology = "SQLite"; owningTeam = "Edge"; }
        doc /* A code cache that can block a code. A blocked code is not valid. */
        port codeBlocking : ~CodeBlockingPort;

        part entries : CachedCode [0..*] {
            ref port :>> codeBlocking = ChilledCodeCache::codeBlocking;
        }
    }

    part def ChilledCloudConnector specializes CloudConnector {
        @SoftwareComponent { kind = ComponentKind::firmware; technology = "Rust"; owningTeam = "Edge"; }
        doc /* Also sends unsafe parcel reports. It queues them while the locker is offline. */
        attribute lockerId : String;
        port reports : ~ColdChainReportPort;
        port coldChainUplink : ColdChainUplinkPort;

        perform action sendReport : SendUnsafeParcelReport {
            attribute :>> lockerId = ChilledCloudConnector::lockerId;
            ref port :>> reports = ChilledCloudConnector::reports;
            ref port :>> uplink = coldChainUplink;
        }
    }

    part def ChilledLockerFirmware specializes LockerFirmware {
        @SoftwareComponent { kind = ComponentKind::firmware; technology = "Embedded Linux"; owningTeam = "Edge"; }
        port coldChainUplink : ColdChainUplinkPort;
        port sensors : ~TemperatureSensorPort [0..*];

        part :>> codeCache : ChilledCodeCache;
        part :>> cloudConnector : ChilledCloudConnector {
            attribute :>> lockerId = ChilledLockerFirmware::lockerId;
        }
        part temperatureMonitor : TemperatureMonitor;

        bind coldChainUplink = cloudConnector.coldChainUplink;
        bind sensors = temperatureMonitor.sensors;

        interface : CodeBlockingInterface connect temperatureMonitor.codeBlocking to codeCache.codeBlocking;
        interface : ColdChainReportInterface connect temperatureMonitor.reports to cloudConnector.reports;

        // LockerFirmware binds memoryFootprintMiB, so a specialisation cannot replace it.
        attribute chilledMemoryFootprintMiB : Integer =
            memoryFootprintMiB + temperatureMonitor.memoryFootprintMiB;
    }

    // ------------------------------------------------------------------
    // Cloud
    // ------------------------------------------------------------------
    part def ChilledApiGateway specializes ApiGateway {
        @SoftwareComponent { kind = ComponentKind::gateway; technology = "Envoy"; owningTeam = "Platform"; }
        port :>> carrierApi : ChilledCarrierApi;
    }

    part def ChilledLockerFleetService specializes LockerFleetService {
        @SoftwareComponent { kind = ComponentKind::service; technology = "Go"; owningTeam = "Edge"; }
        port coldChainUplink : ~ColdChainUplinkPort;
        port coldChainEvents : EventPublisher;

        perform action publishBroken : PublishColdChainBroken {
            ref port :>> uplink = coldChainUplink;
            ref port :>> events = coldChainEvents;
        }
    }

    part def ColdChainService specializes Component {
        @SoftwareComponent { kind = ComponentKind::service; technology = "Kotlin"; owningTeam = "Parcels"; }
        doc /* Tells the grocery chain that booked the parcel, through its webhook. */
        port coldChainEvents : ~EventPublisher;
        port alerts : ColdChainAlertPort;
        attribute dispatchDelay :> ISQ::duration default 2 [SI::s];
        attribute :>> processingTime = 0.1 [SI::s];

        perform action alertChain : AlertGroceryChain {
            ref port :>> events = coldChainEvents;
            ref port :>> alerts = ColdChainService::alerts;
        }
    }

    part def ChilledCloudBackend specializes CloudBackend {
        port :>> carrierApi : ChilledCarrierApi;
        port coldChainUplink : ~ColdChainUplinkPort;
        port coldChainAlerts : ColdChainAlertPort;

        part :>> gateway : ChilledApiGateway;
        part :>> fleet : ChilledLockerFleetService;
        part coldChain : ColdChainService;

        bind coldChainUplink = fleet.coldChainUplink;
        bind coldChainAlerts = coldChain.alerts;

        interface : EventChannel connect fleet.coldChainEvents to coldChain.coldChainEvents;
    }

    // ------------------------------------------------------------------
    // White-box design
    // ------------------------------------------------------------------
    part def ChilledParcelHubPlatform
        specializes ParcelHubPlatform, ParcelHubCapstoneSolutionContext::ChilledParcelHubSystem {

        part :>> locker : ChilledLockerFirmware;
        part :>> cloud : ChilledCloudBackend;

        bind coldChainAlerts = cloud.coldChainAlerts;

        interface : ColdChainUplinkInterface connect locker.coldChainUplink to cloud.coldChainUplink;

        attribute :>> coldestTemperature = locker.temperatureMonitor.coldestTemperature;
        attribute :>> warmestTemperature = locker.temperatureMonitor.warmestTemperature;
        attribute :>> unsafeAfter = locker.temperatureMonitor.unsafeAfter;

        // Estimate while online: 0.05 + 0.1 + 0.1 + 2 = 2.25 s, against 300 s in SR-12.
        // It leaves out the MQTT transit and the event bus.
        attribute :>> unsafeAlertDelay =
            locker.temperatureMonitor.processingTime + cloud.fleet.processingTime +
            cloud.coldChain.processingTime + cloud.coldChain.dispatchDelay;
    }
}
