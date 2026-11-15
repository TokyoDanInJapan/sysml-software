package ParcelHubS6_Exercise {
    doc /* Exercise for module S6. Handle jammed doors and add a parcel reminder. */

    private import ScalarValues::*;
    private import ParcelHubInterfaces::Messages::*;
    private import ParcelHubBehaviour::*;

    // TODO 1: Add item def DoorJammed. Copy CompartmentLifecycle from
    //         PH05_Behaviour.sysml into this package as RobustCompartmentLifecycle,
    //         then add transitions from depositing and collecting to outOfService.

    // TODO 2: Add item def ReminderDue. Write ParcelLifecycleWithReminder:
    //         after 48 hours in inLocker, send ReminderDue via a notification port
    //         and go to the new state reminded.
}
