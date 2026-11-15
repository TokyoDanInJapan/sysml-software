package SWF8_Analysis {
    private import ScalarValues::*;
    private import NumericalFunctions::*;
    private import SequenceFunctions::*;
    private import ISQ::*;
    private import SI::*;

    enum def ServiceTier {
        enum premium;
        enum regular;
    }

    // ------------------------------------------------------------------
    // A reusable calculation: allowed downtime for an availability target
    // ------------------------------------------------------------------
    calc def AllowedDowntime {
        doc
        /* Returns the allowed downtime in minutes for a period of periodMinutes. */
        in attribute availability : Real;
        in attribute periodMinutes : Real;
        return downtimeMinutes : Real = (1 - availability) * periodMinutes;
    }

    // ------------------------------------------------------------------
    // One stage on the path of a request
    // ------------------------------------------------------------------
    part def ProcessingStage {
        attribute latency :> ISQ::duration default 0.01 [s];
        attribute monthlyCost : Real default 0.0;
    }

    // ------------------------------------------------------------------
    // The synchronous path of one checkout request, with roll-ups
    // ------------------------------------------------------------------
    part def RequestPath {
        doc
        /* The synchronous path of one checkout request through the system.
         * The values are the measured 95th percentile latencies of each stage.
         */

        abstract ref part stages : ProcessingStage [*] = (gateway, auth, checkout, database);

        ref part gateway : ProcessingStage subsets stages {
            attribute :>> latency := 0.005 [s];
            attribute :>> monthlyCost := 120.0;
        }
        ref part auth : ProcessingStage subsets stages {
            attribute :>> latency := 0.02 [s];
            attribute :>> monthlyCost := 200.0;
        }
        ref part checkout : ProcessingStage subsets stages {
            attribute :>> latency := 0.06 [s];
            attribute :>> monthlyCost := 450.0;
        }
        ref part database : ProcessingStage subsets stages {
            attribute :>> latency := 0.08 [s];
            attribute :>> monthlyCost := 900.0;
        }

        // Aggregation over the collection of stages
        attribute stageCount : Natural = size(stages);
        attribute totalLatency :> ISQ::duration := sum(stages.latency);
        attribute totalMonthlyCost : Real := sum(stages.monthlyCost);

        // Comparison with a budget
        attribute latencyBudget :> ISQ::duration = 0.2 [s];
        attribute withinBudget : Boolean = totalLatency <= latencyBudget;

        // A conditional expression
        attribute tier : ServiceTier = if totalLatency <= 0.1 [s] ? ServiceTier::premium else ServiceTier::regular;

        // Invocation of a calculation: 99.9 % over 30 days
        attribute allowedDowntime : Real = AllowedDowntime(0.999, 43200.0);
    }
}
