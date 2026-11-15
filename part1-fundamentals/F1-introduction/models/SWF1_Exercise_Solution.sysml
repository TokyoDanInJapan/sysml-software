package SWF1_Exercise_Solution {
    private import ScalarValues::*;

    part def WebApplication {
        part frontEnd : FrontEnd;
        part backEnd : BackEnd;
        part database : Database;
        part cache : Cache;
        part jobRunner : JobRunner;
    }

    part def FrontEnd {
        attribute framework : String default "React";
    }

    part def BackEnd {
        attribute implementationLanguage : String default "Python";
        attribute instances : Integer default 2;
    }

    part def Database {
        attribute engine : String default "PostgreSQL";
    }

    part def Cache {
        doc
        /* An in-memory key-value store that keeps recent query results. */

        attribute maxEntries : Integer default 10000;
    }

    part def JobRunner {
        doc
        /* Runs scheduled background jobs, such as the nightly report. */

        attribute schedule : String default "0 2 * * *";
    }
}
