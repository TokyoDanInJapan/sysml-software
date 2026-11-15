# F5: Connections, ports, interfaces, items and flows

Software components are only useful when they talk to each other, and SysML v2 models that communication explicitly. **Ports** are the API contracts of a component. **Interfaces** connect compatible ports. **Items** are the messages, and **flows** say which message moves in which direction. Connections between parts say which components know about each other. This module builds a browser, web server and database system to show all five concepts.

## Learning objectives

After this module, you can:

- Define a port with directed `in` and `out` items, and use conjugation `~` for the opposite side.
- Define an interface that connects two ports and contains flows.
- Define a connection between parts, with ends and cross-subsetting.
- Connect parts in a context with `connect`, and delegate a port with `bind`.
- Map these concepts to APIs, clients, servers and messages.

## Concepts

### Ports and directed features

A **port definition** describes a connection point and what passes through it. Directed features say which way each item moves, as seen from the owner of the port.

```sysml
port def HttpApi {
    in item request : HttpRequest;
    out item response : HttpResponse;
}
```

Write the port definition from the provider side. The server receives a request and sends a response.

### Conjugation

The client side of the same contract has every direction reversed. The tilde `~` gives this **conjugated** port type, so you do not have to define a second port.

```sysml
part def WebServer {
    port http : HttpApi;      // provides the API
}
part def WebBrowser {
    port http : ~HttpApi;     // consumes the API: out request, in response
}
```

| SysML v2 | Software analogue | Where the analogy breaks |
|---|---|---|
| `port def` | API contract, interface in code, OpenAPI document | A port has no operations. It describes what flows in and out |
| Port typed `P` | Server, provider, implementer | The same port definition can describe both sides |
| Port typed `~P` | Client, consumer | |
| `item def` | Message, payload, request or response body | An item can also be a physical thing, such as a parcel |

### Interfaces and flows

An **interface definition** connects two ports. Its **ends** say which port types it accepts. Its **flows** say which items move between the ends.

```sysml
interface def HttpInterface {
    end port client : ~HttpApi;
    end port server : HttpApi;

    flow of HttpRequest from client.request to server.request;
    flow of HttpResponse from server.response to client.response;
}
```

A flow goes from an `out` feature to an `in` feature. `client.request` is `out`, because the client port is conjugated. `server.request` is `in`. A synchronous request and response becomes two flows in opposite directions.

### Connections between parts

A **connection definition** links parts rather than ports. Use it when the relationship between components matters, not only the messages. For example, a web server holds a database session.

```sysml
part def WebServer {
    ref part database : Database [0..1];
}
part def Database {
    ref part clients : WebServer [*];
}

connection def DatabaseSession {
    end part server : WebServer crosses database.clients;
    end part database : Database crosses server.database;

    interface : SqlInterface connect server.sql to database.sql;
}
```

`crosses` is **cross-subsetting**. When a session connects a server and a database, the server appears in the database's `clients`, and the database becomes the server's `database`. The connection keeps the two reference features consistent. The connection can also contain the interface that connects the ports.

### Connecting in a context

Connect parts and ports inside the definition that owns them.

```sysml
part def WebSystem {
    port publicHttp : HttpApi;

    part browser : WebBrowser;
    part server : WebServer;
    part db : Database;

    bind publicHttp = server.http;

    interface browsing : HttpInterface connect browser.http to server.http;
    connection session : DatabaseSession connect server to db;
}
```

- `connect a to b` fills the two ends of the interface or connection, in order.
- `bind a = b` says that two features are the same thing. Here, the port on the system boundary is the web server's port. This is **delegation**, similar to exposing an inner service through a gateway.

## Worked example

Open [`models/SWF5_ConnectionsInterfaces.sysml`](models/SWF5_ConnectionsInterfaces.sysml).

1. Find the two port definitions. Each one is written from the provider side.
2. Find which components use `~`. These are the clients.
3. Read the flows in `HttpInterface`. Check that each flow goes from an `out` feature to an `in` feature.
4. Read `DatabaseSession`. Follow the `crosses` clauses to the reference features in `WebServer` and `Database`.
5. In `WebSystem`, find the binding of the boundary port and the two connections.

## Common mistakes

- Defining two port definitions for the client and server sides. Define one and conjugate it.
- Writing a flow from an `in` feature or to an `out` feature. Check the direction from each end.
- Connecting ports in the wrong order. The order after `connect` must match the order of the ends.
- Using a connection when only messages matter. Use an interface between ports. Use a connection between parts when the relationship itself matters.
- Forgetting the boundary port of a subsystem. Without it, outside components must reach inside the subsystem, which breaks encapsulation.

## Exercise

Start from [`models/SWF5_Exercise_Challenge.sysml`](models/SWF5_Exercise_Challenge.sysml). It describes a publish-subscribe system with a producer, a message broker and a consumer.

1. Define the port `PublishApi` from the broker side. The broker receives an `OrderEvent` and returns an `Ack`.
2. Define the port `SubscribeApi` from the broker side. The broker sends an `OrderEvent` and receives an `Ack`.
3. Add the ports `publisher` to `Producer`, `inbound` and `outbound` to `MessageBroker`, and `subscriber` to `Consumer`. Use conjugation for the client sides.
4. Define `PublishInterface` and `SubscribeInterface`, each with two ends and two flows.
5. In `OrderEventSystem`, connect the producer to the broker and the broker to the consumer.

The solution is in [`models/SWF5_Exercise_Solution.sysml`](models/SWF5_Exercise_Solution.sysml).

## Further reading

- Module [S4](../../part2-software-design/S4-logical-architecture/README.md) connects software components through ports and delegation.
- Module [S5](../../part2-software-design/S5-interfaces-and-data/README.md) models APIs, messages and protocols as interfaces and items.
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/)
- [SysML v2 cheat sheet](https://sensmetry.com/sysml-cheatsheet/)
