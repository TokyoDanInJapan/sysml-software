package SWF1_Exercise_Challenge {
    private import ScalarValues::*;

    part def WebApplication {
        part frontEnd : FrontEnd;
        part backEnd : BackEnd;
        part database : Database;

        // TODO 1: Add a part "cache" typed by a new definition "Cache".
        // TODO 2: Add a part "jobRunner" typed by a new definition "JobRunner".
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

    // TODO 3: Define "Cache" with an attribute "maxEntries" (Integer, default 10000).
    // TODO 4: Define "JobRunner" with an attribute "schedule" (String, default "0 2 * * *").
    // TODO 5: Add a doc comment to every new definition.
}
