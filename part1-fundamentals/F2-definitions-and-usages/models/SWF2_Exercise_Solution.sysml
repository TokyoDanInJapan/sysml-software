package SWF2_Exercise_Solution {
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

    part def GpuWorker specializes Worker {
        attribute redefines threads default 8;
    }

    part def CronScheduler specializes JobScheduler {
        attribute :>> pollIntervalSeconds default 1;
    }

    part def ReportingPlatform {
        part scheduler : CronScheduler {
            attribute :>> maxWorkers = 2;

            part primary : GpuWorker subsets workers;
            part backup : Worker subsets workers;
        }
    }
}
