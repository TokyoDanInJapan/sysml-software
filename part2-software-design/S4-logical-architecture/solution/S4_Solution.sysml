package ParcelHubS4_Solution {
    doc /* Solution for the module S4 exercise. */

    private import ScalarValues::*;
    private import ParcelHubFoundation::*;
    private import ParcelHubInterfaces::Ports::*;
    private import ParcelHubInterfaces::Interfaces::*;
    private import ParcelHubLogicalArchitecture::CloudServices::*;

    part def AuditLogService specializes Component {
        @SoftwareComponent { kind = ComponentKind::service; technology = "Go"; owningTeam = "Security"; }
        doc /* Writes every booking event and the hash of every issued code to an append-only log. Each event waits for its log entry. */
        port bookingEvents : ~EventPublisher;
        port codeEvents : ~EventPublisher;
        attribute :>> processingTime = 0.05 [SI::s];
    }

    part def AuditedCloudBackend specializes CloudBackend {
        part auditLog : AuditLogService;

        interface : EventChannel connect bookings.events to auditLog.bookingEvents;
        interface : EventChannel connect accessCodes.codeEvents to auditLog.codeEvents;

        // Each event waits for its log entry, so the log is in series on the notification path: 20.6 s + 0.05 s = 20.65 s.
        // This is still less than the 60 s limit of SR-03.
        attribute :>> notificationDelay =
            fleet.processingTime + bookings.processingTime + accessCodes.processingTime +
            auditLog.processingTime + notifications.processingTime + notifications.dispatchDelay;
    }
}
