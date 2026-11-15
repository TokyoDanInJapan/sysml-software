package ParcelHubS7_Solution {
    doc /* Solution for the module S7 exercise. */

    private import ScalarValues::*;
    private import ParcelHubFoundation::*;
    private import ParcelHubLogicalArchitecture::*;
    private import ParcelHubDeployment::*;
    private import ParcelHubDeployment::Platforms::*;

    part def SatelliteModem specializes NetworkConnection {
        doc /* Satellite connection for remote sites. */
        attribute driverMemoryMiB : Integer = 20;
    }

    // A variation is a closed set, so it cannot specialise Connectivity to add a
    // variant. It specialises the abstract NetworkConnection instead.
    variation part def ExtendedConnectivity specializes NetworkConnection {
        variant part lte : LteModem;
        variant part ethernet : EthernetAdapter;
        variant part satellite : SatelliteModem;
    }

    part ruralNetwork :> deploymentFamily {
        doc /* Lockers at remote sites: public cloud hosting and satellite connections. */
        part redefines hosting = hosting::publicCloud;
        part redefines lockerUnits {
            part redefines connectivity : ExtendedConnectivity = ExtendedConnectivity::satellite;
        }

        // 240 MiB firmware + 20 MiB driver = 260 MiB. This is more than 256 MiB,
        // so the constraint fails. The model shows the problem before any hardware exists.
        // Options: a smaller UI, a board with 1 GiB of memory, or a relaxed headroom rule.
        assert constraint satelliteMemoryHeadroom {
            logical.locker.memoryFootprintMiB + 20 <= 256
        }
    }
}
