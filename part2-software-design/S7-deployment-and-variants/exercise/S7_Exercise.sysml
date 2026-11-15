package ParcelHubS7_Exercise {
    doc /* Exercise for module S7. Add a satellite connectivity variant and a rural configuration. */

    private import ScalarValues::*;
    private import ParcelHubFoundation::*;
    private import ParcelHubLogicalArchitecture::*;
    private import ParcelHubDeployment::*;
    private import ParcelHubDeployment::Platforms::*;

    // TODO 1: Add part def SatelliteModem that specializes NetworkConnection.

    // TODO 2: Add variation part def ExtendedConnectivity that specializes
    //         NetworkConnection, with the variants lte, ethernet and satellite.
    //         It cannot specialise Connectivity, because a variation is a closed set.

    // TODO 3: Add part ruralNetwork that specializes deploymentFamily. Select
    //         publicCloud hosting. In lockerUnits, redefine connectivity with the
    //         type ExtendedConnectivity and select the satellite variant. Add an
    //         asserted constraint for the memory of the firmware plus a 20 MiB driver.
}
