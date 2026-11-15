package SWF6_Exercise_Solution {
    private import ScalarValues::*;
    private import SI::*;

    item def Dispatch;
    item def Completed;
    item def Failed;
    item def Cancel;

    state def JobLifecycle {
        attribute retries : Integer default 0;
        attribute maxRetries : Integer default 3;

        first start
            then queued;

        state queued;
            accept Dispatch then running;
            accept Cancel then cancelled;

        state running {
            entry action startTimer;
            exit action stopTimer;
        }
            accept Completed then succeeded;
            accept Failed then failed;
            accept after 10 [SI::minute] then failed;

        state failed;
            accept when retries < maxRetries then queued;
            accept when retries >= maxRetries then deadLetter;

        state succeeded;
        state cancelled;
        state deadLetter;
    }

    action def RunJob {
        first start;
        then action fetchInput;
        then fork;
            then compute;
            then writeLog;

        action compute;
            then j;
        action writeLog;
            then j;
        join j;

        then action storeResult;
    }

    part def JobWorker {
        perform action run : RunJob;
        exhibit state job : JobLifecycle;
    }
}
