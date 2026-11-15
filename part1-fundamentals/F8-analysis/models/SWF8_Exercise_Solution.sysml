package SWF8_Exercise_Solution {
    private import ScalarValues::*;
    private import NumericalFunctions::*;
    private import SequenceFunctions::*;
    private import ISQ::*;
    private import SI::*;

    part def ProcessingStage {
        attribute latency :> ISQ::duration default 0.01 [s];
        attribute monthlyCost : Real default 0.0;
    }

    calc def ExpectedLatency {
        in attribute hitRatio : Real;
        in attribute hitLatency :> ISQ::duration;
        in attribute missLatency :> ISQ::duration;
        return expected :> ISQ::duration = hitRatio * hitLatency + (1 - hitRatio) * missLatency;
    }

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
            // 0.9 * 0.002 s + 0.1 * 0.08 s = 0.0098 s
            attribute :>> latency := ExpectedLatency(0.9, 0.002 [s], 0.08 [s]);
            attribute :>> monthlyCost := 1100.0;
        }

        attribute totalLatency :> ISQ::duration := sum(stages.latency);
        attribute totalMonthlyCost : Real := sum(stages.monthlyCost);
        attribute latencyBudget :> ISQ::duration = 0.1 [s];
        attribute withinBudget : Boolean = totalLatency <= latencyBudget;

        attribute headroom :> ISQ::duration = latencyBudget - totalLatency;
        attribute deployable : Boolean = withinBudget and totalMonthlyCost <= 2000.0;
    }
}
