package SWF6_Exercise_Challenge {
    private import ScalarValues::*;
    private import SI::*;

    // Events for a background job
    item def Dispatch;
    item def Completed;
    item def Failed;
    item def Cancel;

    state def JobLifecycle {
        attribute retries : Integer default 0;
        attribute maxRetries : Integer default 3;

        // TODO 1: Start in "queued".
        // TODO 2: queued -> running on Dispatch. queued -> cancelled on Cancel.
        // TODO 3: In "running", start a timer on entry and stop it on exit.
        //         running -> succeeded on Completed.
        //         running -> failed on Failed, or after 10 minutes.
        // TODO 4: failed -> queued when retries < maxRetries.
        //         failed -> deadLetter when retries >= maxRetries.
        // TODO 5: Add the end states succeeded, cancelled and deadLetter.
    }

    action def RunJob {
        // TODO 6: fetchInput, then compute and writeLog in parallel,
        //         then storeResult after both finish.
    }

    part def JobWorker {
        // TODO 7: The worker performs RunJob and exhibits JobLifecycle.
    }
}
