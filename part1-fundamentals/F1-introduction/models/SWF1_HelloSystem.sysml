package SWF1_HelloSystem {
    private import ScalarValues::*;

    // A first SysML v2 model: a small web application.
    // Read it from the top down. Each "part def" defines a kind of thing.
    // Each "part" inside a definition is a usage of another definition.

    part def WebApplication {
        doc
        /* A small web application with a front end, a back end and a database. */

        part frontEnd : FrontEnd;
        part backEnd : BackEnd;
        part database : Database;
    }

    part def FrontEnd {
        doc
        /* The single-page application that runs in the user's browser. */

        attribute framework : String default "React";
    }

    part def BackEnd {
        doc
        /* The HTTP service that holds the business logic. */

        attribute implementationLanguage : String default "Python";
        attribute instances : Integer default 2;
    }

    part def Database {
        doc
        /* The relational database that stores the application data. */

        attribute engine : String default "PostgreSQL";
    }
}
