package SWF2_Exercise_Challenge {
    private import ScalarValues::*;

    item def Job {
        attribute name : String;
    }

    part def Worker {
        attribute threads : Integer default 1;
    }

    part def JobScheduler {
        attribute maxWorkers : Integer default 4;
        attribute pollIntervalSeconds : Integer default 60;
        part workers : Worker [*];
        item queue : Job [*];
    }

    // TODO 1: Define "GpuWorker" as a specialisation of Worker.
    //         Redefine "threads" with the default 8.

    // TODO 2: Define "CronScheduler" as a specialisation of JobScheduler.
    //         Redefine "pollIntervalSeconds" with the default 1.

    part def ReportingPlatform {
        // TODO 3: Add a part "scheduler" typed by CronScheduler.
        //         In this context, bind maxWorkers to the fixed value 2.

        // TODO 4: Inside "scheduler", add two workers "primary" and "backup"
        //         that subset "workers". Make "primary" a GpuWorker.
    }
}
