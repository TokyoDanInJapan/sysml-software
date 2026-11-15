package SWF2_DefinitionsUsages {
    private import ScalarValues::*;

    enum def Protocol {
        enum http;
        enum https;
        enum grpc;
    }

    // ------------------------------------------------------------------
    // Items: things that flow or are stored, such as messages and files
    // ------------------------------------------------------------------
    item def HttpRequest {
        attribute path : String;
        attribute body : String;
    }

    // ------------------------------------------------------------------
    // Definitions with default values
    // ------------------------------------------------------------------
    abstract part def Service {
        doc
        /* Any network service that listens on a port. */

        attribute protocol : Protocol default Protocol::http;
        attribute listenPort : Integer default 8080;
        part cache : Cache [0..1];
        item lastRequest : HttpRequest [0..1];
    }

    part def Cache {
        attribute maxEntries : Integer default 1000;
    }

    // Specialisation of definitions: "specializes" and its shorthand ":>"
    part def InMemoryCache specializes Cache;

    part def DistributedCache :> Cache {
        attribute nodes : Integer default 3;
    }

    // Redefinition: change inherited features
    part def WebServer specializes Service {
        attribute redefines protocol default Protocol::https;
        attribute :>> listenPort default 443;
    }

    part def CheckoutService :> Service {
        // Narrow the type of the inherited cache.
        part :>> cache : DistributedCache;
    }

    // ------------------------------------------------------------------
    // Usages in a context
    // ------------------------------------------------------------------
    part def OnlineShop {
        part webServer : WebServer;

        // Bind a fixed value in this context with "=".
        part checkout : CheckoutService {
            attribute :>> listenPort = 9000;
        }

        // Subsetting: catalogue and search are members of the collection "services".
        abstract part services : Service [*];
        part catalogue : Service subsets services {
            part :>> cache : InMemoryCache;
        }
        part search : Service subsets services;

        // An initial value with ":=" can change later.
        attribute openConnections : Integer := 0;
    }
}
