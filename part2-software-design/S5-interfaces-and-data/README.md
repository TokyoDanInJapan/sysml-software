# S5: Interfaces, APIs and data

Interfaces are where software teams depend on each other, so they deserve the most precise part of the model. In SysML v2, a port definition is an API contract, an item definition is a message, and an interface definition connects two ports and lists the messages that flow between them. This module walks through `PH04_Interfaces.sysml`.

## Learning objectives

After this module, you can:

- Model messages and data contracts with item definitions, attribute definitions and enumerations.
- Model an API contract as a port definition with directed features.
- Use conjugated ports for the client side of a contract.
- Model synchronous request and response, and asynchronous events, as interfaces with flows.
- Record the transport protocol with metadata, and version an API with specialisation.

## Messages

Use an `item def` for a message that moves between components. Use an `attribute def` or `enum def` for a value with no identity, such as a size or a state.

```sysml
enum def CompartmentSize {
    enum small;
    enum medium;
    enum large;
}

item def BookingRequest {
    doc /* A courier company asks for a compartment for one parcel. */
    attribute parcelId : String;
    attribute size : CompartmentSize;
    attribute recipientPhone : String;
    attribute preferredLockerId : String [0..1];
}
```

Model the fields that the design depends on. The full JSON schema or Protobuf file stays in the code repository. A script can compare the two and report differences.

`preferredLockerId` is optional, so it has the multiplicity `[0..1]`.

Some messages carry security decisions. The `CodeIssued` message carries a hash, not the code. It also carries `expiresAt`, so that a locker can expire a code without the cloud. The `doc` comment records the reason, and a reviewer can check it.

## Ports as API contracts

A port definition lists what crosses the boundary, with a direction for each feature. Write the directions from the side that provides the API.

```sysml
port def CarrierApi {
    doc
    /* Booking API for courier companies, seen from the provider side.
     * A client uses the conjugated port ~CarrierApi.
     */
    in item bookingRequest : BookingRequest;
    out item bookingResponse : BookingResponse;
}
```

The client side uses the conjugated port `~CarrierApi`. Conjugation reverses every direction, so `bookingRequest` becomes `out` and `bookingResponse` becomes `in`. You write each contract once and use it from both sides.

| Component | Port | Port type | `bookingRequest` direction |
|---|---|---|---|
| `ApiGateway` | `carrierApi` | `CarrierApi` | `in` |
| `CarrierSystem` | `bookingClient` | `~CarrierApi` | `out` |

## Interfaces and flows

An interface definition has two `end` ports and the flows between them. A flow states which message moves from which port feature to which port feature.

### Synchronous request and response

```sysml
interface def CarrierApiInterface {
    @Protocol { kind = ProtocolKind::https; version = "REST over HTTP/2"; }
    end port client : ~CarrierApi;
    end port provider : CarrierApi;

    flow of BookingRequest from client.bookingRequest to provider.bookingRequest;
    flow of BookingResponse from provider.bookingResponse to client.bookingResponse;
}
```

A request and response pair is two flows in opposite directions. The model does not say that the client waits. If the waiting matters, model it in the behaviour (module S6).

### Asynchronous messaging

The link between a locker and the cloud uses MQTT. Messages travel in both directions, and neither side waits for the other.

```sysml
interface def LockerCloudInterface {
    @Protocol { kind = ProtocolKind::mqtt; version = "5.0"; }
    end port locker : LockerCloudPort;
    end port cloud : ~LockerCloudPort;

    flow of DepositEvent from locker.depositEvent to cloud.depositEvent;
    flow of CollectionEvent from locker.collectionEvent to cloud.collectionEvent;
    flow of Heartbeat from locker.heartbeat to cloud.heartbeat;
    flow of SyncRequest from locker.syncRequest to cloud.syncRequest;
    flow of BookingConfirmed from cloud.bookingConfirmed to locker.bookingConfirmed;
    flow of CodeIssued from cloud.codeIssued to locker.codeIssued;
    flow of UnlockCommand from cloud.remoteUnlock to locker.remoteUnlock;
}
```

### Publish and subscribe

The cloud services use an event bus. One publisher port can connect to many subscribers. Each subscriber uses the conjugated port.

```sysml
port def EventPublisher {
    out item domainEvent : DomainEvent;
}

interface def EventChannel {
    end port publisher : EventPublisher;
    end port subscriber : ~EventPublisher;
    flow of DomainEvent from publisher.domainEvent to subscriber.domainEvent;
}
```

A message with sensitive data gets its own port and interface. The notification service needs the pickup code, because it tells the recipient. Nobody else does. `PickupChannel` carries the code to that one service, and `codeEvents` carries only the hash:

```sysml
item def PickupCodeReady {
    attribute bookingId : String;
    attribute recipientPhone : String;
    attribute pickupCode : String;
}

interface def PickupChannel {
    @Protocol { kind = ProtocolKind::eventBus; version = "CloudEvents 1.0"; }
    end port publisher : PickupPublisher;
    end port subscriber : ~PickupPublisher;
    flow of PickupCodeReady from publisher.pickupCodeReady to subscriber.pickupCodeReady;
}
```

SR-07 forbids storing the code, so no service can look it up later. For this reason, `ParcelInfo` carries the state of a parcel and no code.

## Protocol metadata

`Protocol` is a metadata definition from `PH00_Foundation.sysml`. It records the transport that realises each interface. `inProcess` is for calls inside one process, such as the code check in the locker. Events between cloud services use `eventBus`, because each service is a container of its own (module S7). A script can use it to generate an interface catalogue, or to check rules such as "every external interface uses HTTPS or MQTT over TLS".

## Versioning an API

Specialise a port definition to add a feature in a backwards-compatible way. Existing clients still match the original contract.

```sysml
port def CarrierApiV2 specializes CarrierApi {
    in item cancellationRequest : CancellationRequest;
    out item cancellationResponse : CancellationResponse;
}
```

A change that is not backwards compatible, such as a removed field, needs a new port definition. Keep both definitions while clients migrate.

## From the model to API specifications

The interface view maps directly to common API description formats:

| SysML v2 element | OpenAPI (synchronous) | AsyncAPI (asynchronous) |
|---|---|---|
| `port def` | API or tag | Channel group |
| `in item` on the provider side | Request body | Subscribe operation |
| `out item` on the provider side | Response body | Publish operation |
| `item def` | Schema | Message payload |
| `@Protocol` | Server URL scheme | Server protocol |

A tool that reads the model can generate skeleton specifications, or check existing specifications against the model.

## Common mistakes

- Writing the directions from the client side in one port definition and from the provider side in another. Choose one convention, document it and keep to it.
- Two port definitions for the two sides of one API. Use one definition and conjugation.
- Flows that refer to a port feature with the wrong direction. A flow goes from an `out` feature to an `in` feature.
- Modelling every field of a large schema. Model what the design relies on.

## Exercise

Work in [`exercise/S5_Exercise.sysml`](exercise/S5_Exercise.sysml).

This exercise continues from module S2, where you added the `CancelBooking` use case.

1. Add the messages `CancellationRequest` (with `bookingId`) and `CancellationResponse` (with `bookingId` and `cancelled : Boolean`).
2. Add `CarrierApiV2` as a specialisation of `CarrierApi`.
3. Add `CarrierApiV2Interface` with the client and provider ends and all four flows.
4. Add the `Protocol` metadata.

A solution is in [`solution/S5_Solution.sysml`](solution/S5_Solution.sysml).

## Go deeper

- Part 1 module [F5](../../part1-fundamentals/F5-connections-and-interfaces/README.md)
- Module [S4](../S4-logical-architecture/README.md), which uses these interfaces between components
