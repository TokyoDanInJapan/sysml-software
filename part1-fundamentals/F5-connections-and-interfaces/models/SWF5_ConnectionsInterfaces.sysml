package SWF5_ConnectionsInterfaces {
    private import ScalarValues::*;

    // ------------------------------------------------------------------
    // Items: the messages that flow between components
    // ------------------------------------------------------------------
    item def HttpRequest {
        attribute path : String;
    }
    item def HttpResponse {
        attribute statusCode : Integer;
    }
    item def SqlQuery {
        attribute statement : String;
    }
    item def ResultSet {
        attribute rowCount : Integer;
    }

    // ------------------------------------------------------------------
    // Port definitions: API contracts, written from the provider side
    // ------------------------------------------------------------------
    port def HttpApi {
        in item request : HttpRequest;
        out item response : HttpResponse;
    }

    port def SqlApi {
        in item query : SqlQuery;
        out item rows : ResultSet;
    }

    // ------------------------------------------------------------------
    // Components. "~" conjugates a port: the client side of the contract.
    // ------------------------------------------------------------------
    part def WebBrowser {
        port http : ~HttpApi;
    }

    part def WebServer {
        port http : HttpApi;
        port sql : ~SqlApi;
        ref part database : Database [0..1];
    }

    part def Database {
        port sql : SqlApi;
        ref part clients : WebServer [*];
    }

    // ------------------------------------------------------------------
    // Interface definitions connect ports and contain the flows
    // ------------------------------------------------------------------
    interface def HttpInterface {
        end port client : ~HttpApi;
        end port server : HttpApi;

        flow of HttpRequest from client.request to server.request;
        flow of HttpResponse from server.response to client.response;
    }

    interface def SqlInterface {
        end port client : ~SqlApi;
        end port server : SqlApi;

        flow of SqlQuery from client.query to server.query;
        flow of ResultSet from server.rows to client.rows;
    }

    // ------------------------------------------------------------------
    // A connection definition between parts, with cross-subsetting.
    // Each end also fills the reference feature on the other end.
    // ------------------------------------------------------------------
    connection def DatabaseSession {
        end part server : WebServer crosses database.clients;
        end part database : Database crosses server.database;

        interface : SqlInterface connect server.sql to database.sql;
    }

    // ------------------------------------------------------------------
    // The system context: connect the parts
    // ------------------------------------------------------------------
    part def WebSystem {
        // The port on the system boundary
        port publicHttp : HttpApi;

        part browser : WebBrowser;
        part server : WebServer;
        part db : Database;

        // Delegate the boundary port to the inner web server.
        bind publicHttp = server.http;

        interface browsing : HttpInterface connect browser.http to server.http;
        connection session : DatabaseSession connect server to db;
    }
}
