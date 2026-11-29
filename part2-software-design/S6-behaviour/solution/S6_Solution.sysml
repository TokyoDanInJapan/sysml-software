package ParcelHubS6_Solution {
    doc /* Solution for the module S6 exercise. */

    private import ScalarValues::*;
    private import ParcelHubInterfaces::Messages::*;
    private import ParcelHubBehaviour::*;

    item def DoorJammed;
    item def ReminderDue;

    state def RobustCompartmentLifecycle {
        doc /* CompartmentLifecycle with handling of jammed doors. */

        attribute compartmentNumber : Integer;
        ref port doorControl;
        ref port cloudLink;

        first start
            then available;

        state available;
            accept BookingConfirmed via cloudLink
                then reserved;
            accept FaultDetected
                then outOfService;

        state reserved;
            accept CourierAuthenticated
                do send new UnlockCommand(compartmentNumber) via doorControl
                then depositing;
            accept after 24 [SI::h]
                then available;

        state depositing;
            accept DoorClosed
                then occupied;
            accept DoorJammed
                then outOfService;

        state occupied;
            accept CodeAccepted
                do send new UnlockCommand(compartmentNumber) via doorControl
                then collecting;
            accept CodeExpired
                then awaitingReturn;

        state collecting;
            accept DoorClosed
                then available;
            accept DoorJammed
                then outOfService;

        state awaitingReturn;
            accept ReturnCompleted
                then available;

        state outOfService;
            accept MaintenanceCompleted
                then available;
    }

    state def ParcelLifecycleWithReminder {
        doc
        /* ParcelLifecycle with a reminder after 48 hours.
         * The code still expires after the full validity period, so the
         * reminded state waits only for the remaining time. The component that
         * exhibits the lifecycle binds codeValidity.
         */

        attribute codeValidity :> ISQ::duration;
        attribute reminderDelay :> ISQ::duration default 48 [SI::h];
        ref port notifications;

        first start
            then announced;

        state announced;
            accept ParcelDeposited
                then inLocker;

        state inLocker;
            accept ParcelCollected
                then collected;
            accept after reminderDelay
                do send new ReminderDue() via notifications
                then reminded;

        state reminded;
            accept ParcelCollected
                then collected;
            accept after codeValidity - reminderDelay
                then expired;

        state expired;
            accept ParcelReturned
                then returned;
            accept ParcelCollected
                then collected;

        state collected;
            then done;
        state returned;
            then done;
    }
}
