package ParcelHubCapstoneSolutionBehaviour {
    doc
    /* Reference solution for the capstone, step 5: the behaviour.
     * CollectParcelFlow of the case study does not change. Its ValidateCode step asks
     * the code cache, and the cache refuses a blocked code (CachedCodeLifecycle).
     */

    private import ScalarValues::*;
    private import ParcelHubBehaviour::*;
    private import ParcelHubInterfaces::Messages::*;
    private import ParcelHubCapstoneSolutionInterfaces::Messages::*;
    private import ParcelHubCapstoneSolutionInterfaces::Ports::*;

    item def TemperatureOutOfRange;
    item def TemperatureInRange;

    // ==================================================================
    // Lifecycles
    // ==================================================================
    state def ChilledParcelLifecycle {
        doc
        /* Lifecycle of the parcel in one chilled compartment.
         *
         * | From       | Event                 | To         |
         * |------------|-----------------------|------------|
         * | safe       | TemperatureOutOfRange | outOfRange |
         * | safe       | ParcelCollected       | collected  |
         * | outOfRange | TemperatureInRange    | safe       |
         * | outOfRange | ParcelCollected       | collected  |
         * | outOfRange | after outOfRangeLimit | unsafe     |
         * | unsafe     | ReturnCompleted       | returned   |
         * | unsafe     | ParcelCollected       | collected  |
         *
         * The time counts without a break: a reading in the range starts it again.
         * The lifecycle ends when the parcel is out, not when the code is accepted, so
         * an abandoned collection is still watched. In unsafe, ParcelCollected can come
         * from a door that was already open. Other events are ignored on purpose. A
         * second TemperatureOutOfRange changes nothing in outOfRange, and food does not
         * become safe again in unsafe.
         */
        attribute bookingId : String;
        attribute outOfRangeLimit :> ISQ::duration;
        ref port codeBlocking : CodeBlockingPort;
        ref port reports : ColdChainReportPort;

        first start
            then safe;

        state safe;
            accept TemperatureOutOfRange
                then outOfRange;
            accept ParcelCollected
                then collected;

        state outOfRange;
            accept TemperatureInRange
                then safe;
            accept ParcelCollected
                then collected;
            accept after outOfRangeLimit
                then unsafe;

        state unsafe {
            entry action makeUnsafe {
                first start;
                then action refuseCode send new BlockCode(bookingId) via codeBlocking;
                then action reportParcel send new ParcelUnsafe(bookingId) via reports;
                then done;
            }
        }
            accept ReturnCompleted
                then returned;
            accept ParcelCollected
                then collected;

        state collected;
            then done;
        state returned;
            then done;
    }

    state def CachedCodeLifecycle {
        doc
        /* Lifecycle of one code in the cache. Only a code in valid is accepted. The state
         * stays with the entry, so a synchronisation does not make a blocked code valid.
         */
        attribute bookingId : String;
        ref port codeBlocking : ~CodeBlockingPort;

        first start
            then valid;

        state valid;
            accept order : BlockCode via codeBlocking
                if order.bookingId == bookingId
                then blocked;
            accept ParcelCollected
                then removed;
            accept CodeExpired
                then removed;

        state blocked;
            accept ReturnCompleted
                then removed;
            accept ParcelCollected
                then removed;

        state removed;
            then done;
    }

    // ==================================================================
    // Workflows: the way of the alert, one component at a time
    // ==================================================================
    action def SendUnsafeParcelReport {
        doc /* Cloud connector. The report waits in the queue while the locker is offline. */
        attribute lockerId : String;
        ref port reports : ~ColdChainReportPort;
        ref port uplink : ColdChainUplinkPort;

        first start;
        then action receive accept unsafeParcel : ParcelUnsafe via reports;
        then action waitUntilOnline;
        then action forward send new UnsafeParcelReport(receive.unsafeParcel.bookingId, lockerId) via uplink;
        then done;
    }

    action def PublishColdChainBroken {
        doc /* Locker fleet service. */
        ref port uplink : ~ColdChainUplinkPort;
        ref port events : ParcelHubInterfaces::Ports::EventPublisher;

        first start;
        then action receive accept report : UnsafeParcelReport via uplink;
        then action publish send new ColdChainBroken("ColdChainBroken", receive.report.bookingId, receive.report.lockerId) via events;
        then done;
    }

    action def AlertGroceryChain {
        doc /* Cold chain service. */
        ref port events : ~ParcelHubInterfaces::Ports::EventPublisher;
        ref port alerts : ColdChainAlertPort;

        first start;
        then action receive accept broken : ColdChainBroken via events;
        then action alert send new ColdChainAlert(receive.broken.bookingId, receive.broken.lockerId) via alerts;
        then done;
    }

    action def CheckTemperature {
        doc
        /* Temperature monitor, once in each sampling interval and compartment. The events
         * go to the controller of the compartment in the reading.
         */
        ref port sensor : ~TemperatureSensorPort;
        attribute lowest :> ISQ::thermodynamicTemperature;
        attribute highest :> ISQ::thermodynamicTemperature;

        first start;
        then action receive accept current : TemperatureReading via sensor;
        then if receive.current.temperature < lowest or receive.current.temperature > highest {
            action raiseOutOfRange;
        } else {
            action raiseInRange;
        }
        then done;
    }
}
