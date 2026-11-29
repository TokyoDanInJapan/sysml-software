package ParcelHubCapstoneSolutionVerification {
    doc
    /* Reference solution for the capstone, step 7: a software requirement, claims and
     * test cases. No test has run. A verdict needs measured values.
     */

    private import ScalarValues::*;
    private import VerificationCases::*;
    private import ParcelHubRequirements::Templates::*;
    private import ParcelHubCapstoneSolutionRequirements::*;
    private import ParcelHubCapstoneSolutionArchitecture::*;

    requirement def <'SWR-05'> TemperatureSampling specializes MaximumDuration {
        doc /* The temperature monitor shall read each chilled compartment at least once a minute. */
        subject monitor : TemperatureMonitor;
        attribute :>> measured = monitor.samplingInterval;
        attribute :>> limit = 60 [SI::s];
    }

    dependency swr05FromSr11 from TemperatureSampling to UnsafeParcelRefused;

    part chilledDesign : ChilledParcelHubPlatform {
        satisfy requirement : LowestTemperature;
        satisfy requirement : HighestTemperature;
        satisfy requirement : UnsafeParcelRefused;
        satisfy requirement : UnsafeParcelAlert;
        satisfy requirement : ChilledCompartmentOnly;
    }

    part temperatureMonitorDesign : TemperatureMonitor {
        satisfy requirement : TemperatureSampling;
    }

    verification def <'TC-09'> TemperatureRangeTest {
        doc /* In a climate chamber at 35 and at -10 degrees Celsius, log the temperature of four full compartments for 72 hours. */
        subject hub : ChilledParcelHubPlatform;
        objective range {
            verify requirement lowest : LowestTemperature;
            verify requirement highest : HighestTemperature;
        }

        attribute coldestMeasured :> ISQ::thermodynamicTemperature;
        attribute warmestMeasured :> ISQ::thermodynamicTemperature;

        first start;
        then action fillCompartments;
        then action logTemperatures;
        then done;

        return verdict : VerdictKind =
            if coldestMeasured >= range.lowest.limit and warmestMeasured <= range.highest.limit
                ? VerdictKind::pass else VerdictKind::fail;
    }

    verification def <'TC-11'> UnsafeParcelTest {
        doc
        /* Offline, with two chilled parcels. Bring the compartment of the first parcel above
         * 8 degrees Celsius at a known time. In separate runs, enter its code once, 12 and
         * 15 minutes after the breach. Repeat below 2 degrees. The log must show that the
         * block is the reason for a refusal. The code of the second parcel must still work.
         */
        subject hub : ChilledParcelHubPlatform;
        objective refusal {
            verify requirement refused : UnsafeParcelRefused;
        }

        attribute acceptedBefore : Boolean;
        attribute refusedBy :> ISQ::duration;
        attribute refusedByBlock : Boolean;
        attribute otherCodeAccepted : Boolean;

        first start;
        then action disconnectNetwork;
        then action startBreach;
        then action enterCodeEarly;
        then action repeatAndEnterCodeLate;
        then action enterOtherCode;
        then done;

        return verdict : VerdictKind =
            if acceptedBefore and refusedByBlock and otherCodeAccepted and refusedBy <= refusal.refused.limit
                ? VerdictKind::pass else VerdictKind::fail;
    }

    verification def <'TC-12'> UnsafeParcelAlertTest {
        doc
        /* Make a parcel unsafe on an online locker, and measure the time to the alert. Make
         * another unsafe on an offline locker, reconnect it, and measure the time from the
         * reconnection to the alert.
         */
        subject hub : ChilledParcelHubPlatform;
        objective alerting {
            verify requirement alerted : UnsafeParcelAlert;
        }

        attribute onlineDelay :> ISQ::duration;
        attribute delayAfterReconnection :> ISQ::duration;

        first start;
        then action alertOnline;
        then action alertAfterReconnection;
        then done;

        return verdict : VerdictKind =
            if onlineDelay <= alerting.alerted.limit and delayAfterReconnection <= alerting.alerted.limit
                ? VerdictKind::pass else VerdictKind::fail;
    }

    verification def <'TC-13'> ChilledBookingTest {
        doc
        /* Send a chilled booking to a locker with a free refrigerated compartment, then to
         * one with ordinary compartments only.
         */
        subject hub : ChilledParcelHubPlatform;
        objective {
            verify requirement chilledOnly : ChilledCompartmentOnly;
        }

        attribute gotRefrigerated : Boolean;
        attribute otherRejected : Boolean;

        first start;
        then action bookWithRefrigeration;
        then action bookWithoutRefrigeration;
        then done;

        return verdict : VerdictKind =
            if gotRefrigerated and otherRejected ? VerdictKind::pass else VerdictKind::fail;
    }

    verification def <'TC-14'> SamplingInspection {
        doc /* Read the log of the temperature monitor for one day, and find the longest time between two readings. */
        subject monitor : TemperatureMonitor;
        objective interval {
            verify requirement sampling : TemperatureSampling;
        }

        attribute longestInterval :> ISQ::duration;

        return verdict : VerdictKind =
            if longestInterval <= interval.sampling.limit ? VerdictKind::pass else VerdictKind::fail;
    }
}
