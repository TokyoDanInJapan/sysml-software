package ParcelHubCapstoneSolutionInterfaces {
    doc /* Reference solution for the capstone, step 4: messages, ports and interfaces. */

    private import ParcelHubFoundation::*;

    package Messages {
        private import ScalarValues::*;
        private import ParcelHubInterfaces::Messages::*;

        item def ChilledBookingRequest specializes BookingRequest {
            doc /* A booking that needs a refrigerated compartment (SR-13). */
        }

        // --- Sensor to monitor ---
        item def TemperatureReading {
            attribute compartmentNumber : Integer;
            attribute temperature :> ISQ::thermodynamicTemperature;
        }

        // --- Inside the locker ---
        item def BlockCode {
            doc /* The code cache no longer accepts the code of this booking. */
            attribute bookingId : String;
        }

        item def ParcelUnsafe {
            attribute bookingId : String;
        }

        // --- Locker to cloud, cloud internals, cloud to grocery chain ---
        item def UnsafeParcelReport {
            attribute bookingId : String;
            attribute lockerId : String;
        }

        item def ColdChainBroken specializes DomainEvent {
            attribute lockerId : String;
        }

        item def ColdChainAlert {
            attribute bookingId : String;
            attribute lockerId : String;
        }
    }

    package Ports {
        private import Messages::*;
        private import ParcelHubInterfaces::Ports::*;

        port def ChilledCarrierApi specializes CarrierApi {
            doc /* The Carrier API with chilled bookings, seen from the provider side. */
            in item chilledBookingRequest : ChilledBookingRequest;
        }

        port def TemperatureSensorPort {
            doc /* One temperature sensor, seen from the sensor. */
            out item reading : TemperatureReading;
        }

        port def CodeBlockingPort {
            doc /* Blocks codes, seen from the component that decides. */
            out item blockCode : BlockCode;
        }

        port def ColdChainReportPort {
            doc /* Reports an unsafe parcel inside the locker, seen from the sender. */
            out item parcelUnsafe : ParcelUnsafe;
        }

        port def ColdChainUplinkPort {
            doc /* Asynchronous link from a locker to the cloud, seen from the locker. */
            out item report : UnsafeParcelReport;
        }

        port def ColdChainAlertPort {
            doc /* Webhook that tells a grocery chain about an unsafe parcel, seen from ParcelHub. */
            out item alert : ColdChainAlert;
        }
    }

    package Interfaces {
        private import Messages::*;
        private import Ports::*;
        private import ParcelHubInterfaces::Messages::*;

        interface def ChilledCarrierApiInterface {
            @Protocol { kind = ProtocolKind::https; version = "REST over HTTP/2"; }
            end port client : ~ChilledCarrierApi;
            end port provider : ChilledCarrierApi;

            flow of BookingRequest from client.bookingRequest to provider.bookingRequest;
            flow of ChilledBookingRequest from client.chilledBookingRequest to provider.chilledBookingRequest;
            flow of BookingResponse from provider.bookingResponse to client.bookingResponse;
        }

        interface def TemperatureSensorInterface {
            @Protocol { kind = ProtocolKind::gpio; version = "1"; }
            end port sensor : TemperatureSensorPort;
            end port monitor : ~TemperatureSensorPort;

            flow of TemperatureReading from sensor.reading to monitor.reading;
        }

        interface def CodeBlockingInterface {
            @Protocol { kind = ProtocolKind::inProcess; version = "1"; }
            end port decider : CodeBlockingPort;
            end port store : ~CodeBlockingPort;

            flow of BlockCode from decider.blockCode to store.blockCode;
        }

        interface def ColdChainReportInterface {
            @Protocol { kind = ProtocolKind::inProcess; version = "1"; }
            end port sender : ColdChainReportPort;
            end port receiver : ~ColdChainReportPort;

            flow of ParcelUnsafe from sender.parcelUnsafe to receiver.parcelUnsafe;
        }

        interface def ColdChainUplinkInterface {
            @Protocol { kind = ProtocolKind::mqtt; version = "5.0"; }
            end port locker : ColdChainUplinkPort;
            end port cloud : ~ColdChainUplinkPort;

            flow of UnsafeParcelReport from locker.report to cloud.report;
        }

        interface def ColdChainAlertInterface {
            @Protocol { kind = ProtocolKind::https; version = "REST over HTTP/2"; }
            end port hub : ColdChainAlertPort;
            end port chain : ~ColdChainAlertPort;

            flow of ColdChainAlert from hub.alert to chain.alert;
        }
    }
}
