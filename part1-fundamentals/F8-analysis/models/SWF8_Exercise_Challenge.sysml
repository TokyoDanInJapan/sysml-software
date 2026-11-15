package SWF8_Exercise_Challenge {
    private import ScalarValues::*;
    private import NumericalFunctions::*;
    private import SequenceFunctions::*;
    private import ISQ::*;
    private import SI::*;

    part def ProcessingStage {
        attribute latency :> ISQ::duration default 0.01 [s];
        attribute monthlyCost : Real default 0.0;
    }

    // TODO 1: Define a calc def "ExpectedLatency" with three inputs:
    //         hitRatio (Real), hitLatency and missLatency (durations).
    //         It returns hitRatio * hitLatency + (1 - hitRatio) * missLatency.

    part def RequestPath {
        abstract ref part stages : ProcessingStage [*] = (gateway, checkout, dataAccess);

        ref part gateway : ProcessingStage subsets stages {
            attribute :>> latency := 0.005 [s];
            attribute :>> monthlyCost := 120.0;
        }
        ref part checkout : ProcessingStage subsets stages {
            attribute :>> latency := 0.06 [s];
            attribute :>> monthlyCost := 450.0;
        }
        ref part dataAccess : ProcessingStage subsets stages {
            // TODO 2: A cache now sits in front of the database. 90 % of reads
            //         hit the cache (0.002 s). The other reads go to the
            //         database (0.08 s). Use ExpectedLatency for the latency.
            attribute :>> latency := 0.08 [s];
            attribute :>> monthlyCost := 1100.0;
        }

        attribute totalLatency :> ISQ::duration := sum(stages.latency);
        attribute totalMonthlyCost : Real := sum(stages.monthlyCost);
        attribute latencyBudget :> ISQ::duration = 0.1 [s];
        attribute withinBudget : Boolean = totalLatency <= latencyBudget;

        // TODO 3: Add "headroom", the latency budget minus the total latency.
        // TODO 4: Add "deployable", which is true only if the path is within
        //         the latency budget and costs at most 2000.0 per month.
    }
}
