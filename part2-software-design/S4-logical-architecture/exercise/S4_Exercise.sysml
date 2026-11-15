package ParcelHubS4_Exercise {
    doc /* Exercise for module S4. Add an audit log service to the cloud back end. */

    private import ScalarValues::*;
    private import ParcelHubFoundation::*;
    private import ParcelHubInterfaces::Ports::*;
    private import ParcelHubInterfaces::Interfaces::*;
    private import ParcelHubLogicalArchitecture::CloudServices::*;

    // TODO 1: Add part def AuditLogService. Specialise Component, add the
    //         SoftwareComponent metadata, and add two subscriber ports
    //         (~EventPublisher): one for booking events and one for code events.

    part def AuditedCloudBackend specializes CloudBackend {
        // TODO 2: Add a part auditLog : AuditLogService.

        // TODO 3: Connect bookings.events and accessCodes.codeEvents to the
        //         audit log with EventChannel interfaces.

        // TODO 4: Redefine notificationDelay to add 0.05 seconds.
    }
}
