# S2: System context, stakeholders and use cases

The context view treats the system as a black box. It names the people and external systems that interact with it, the interfaces at its boundary and the use cases that it supports. Model the context first, because every later view refers to it. This module walks through `PH01_Context.sysml`.

## Learning objectives

After this module, you can:

- Model the system of interest as a black-box `part def` with boundary ports and measurable attributes.
- Model human actors and external systems as part definitions.
- Assemble a context part that connects the actors to the system.
- Write use case definitions with a subject, actors, an objective and steps.
- Reuse common steps with `include use case`.

## The black-box system

The black box has three kinds of features:

- **Ports** for the external interfaces. Each port is typed by an API contract from `PH04_Interfaces.sysml`. Module S5 explains the contracts. For now, read them as named APIs.
- **Attributes** for the measurable properties that the requirements constrain. The black box declares them without values. The design gives them values.
- **No internal parts.** The internal structure belongs to the design (module S4).

```sysml
part def ParcelHubSystem {
    // External interfaces
    port carrierApi : CarrierApi;
    port recipientApi : RecipientApi;
    port touchPanel : TouchPanelPort;
    port messaging : NotificationPort;

    // Measurable properties (constrained in PH02)
    attribute doorOpenLatency :> ISQ::duration;
    attribute notificationDelay :> ISQ::duration;
    attribute codeValidity :> ISQ::duration;
    attribute offlineAutonomy :> ISQ::duration;
    attribute apiAvailability : Real;
    attribute codesStoredInClear : Boolean;
}
```

The attributes are the key to measurable requirements. A requirement such as "unlock within 2 seconds" needs a feature to constrain. Declare that feature on the black box, so that the requirement does not depend on any one design.

## Actors and external systems

Model each actor as a `part def`. Give it the conjugated port of each interface it uses. The conjugated port `~CarrierApi` is the client side of the `CarrierApi` contract.

```sysml
part def CarrierSystem {
    doc /* The IT system of a courier company that books compartments. */
    port bookingClient : ~CarrierApi;
}

part def Recipient {
    doc /* A person who collects a parcel from a locker. */
    port panel : ~TouchPanelPort;
    port app : ~RecipientApi;
}
```

Decide what is inside the system boundary. ParcelHub does not build a recipient app. Courier companies embed the Recipient API in their own tracking apps. The app is outside the boundary, and the Recipient API is an external interface. If ParcelHub built its own app, the app would be a component inside the design, and the boundary would be the app screen.

## The context part

The context part places the system among its actors and connects them. Multiplicities show how many of each actor exist.

```sysml
part parcelHubContext {
    part parcelHub : ParcelHubSystem;

    part recipients : Recipient [*];
    part couriers : Courier [*];
    part operators : Operator [1..*];
    part carrierSystems : CarrierSystem [1..*];
    part messagingGateway : MessagingGateway [1];

    connect carrierSystems.bookingClient to parcelHub.carrierApi;
    connect recipients.app to parcelHub.recipientApi;
    connect recipients.panel to parcelHub.touchPanel;
    connect couriers.panel to parcelHub.touchPanel;
    connect parcelHub.messaging to messagingGateway.inbound;
    connect operators to parcelHub;
}
```

A context part is a usage, not a definition, because there is only one operational context. The last connection has no ports. Use a plain connection when the interface is not yet known.

## Use cases

A use case describes a goal that an actor achieves with the system. In SysML v2, a use case is a kind of action. It has a `subject` (the system), one or more `actor` features and an `objective`.

```sysml
use case def CollectParcel {
    doc /* A recipient takes a parcel out of a locker. */
    subject hub : ParcelHubSystem;
    actor recipient : Recipient;
    objective {
        doc /* The recipient has the parcel and the compartment is free again. */
    }

    include use case authenticate : AuthenticateRecipient;
    action openCompartment;
    action takeParcel;
    action closeDoor;

    first start then authenticate;
    first authenticate then openCompartment;
    first openCompartment then takeParcel;
    first takeParcel then closeDoor;
    first closeDoor then done;
}
```

Points to note:

- The objective is a requirement. Write it as the state of the world when the use case succeeds.
- `include use case` reuses another use case as a step. `AuthenticateRecipient` can then grow on its own, for example to add QR codes.
- The steps are actions with successions, as in module [F6](../../part1-fundamentals/F6-behaviour/README.md). Keep them at the level of the actor's experience. Module S6 refines them into a software workflow.

Use cases in the context part bind their subject to the system usage:

```sysml
use case collect : CollectParcel {
    subject :>> hub = parcelHub;
}
```

## The ParcelHub use cases

| Use case | Primary actor | Goal |
|---|---|---|
| `BookCompartment` | Carrier system | Reserve a compartment of the right size |
| `DeliverParcel` | Courier | Lock the parcel in and notify the recipient |
| `AuthenticateRecipient` | Recipient | Prove the right to a parcel (included) |
| `CollectParcel` | Recipient | Take the parcel out |
| `ReturnExpiredParcel` | Courier | Remove a parcel that nobody collected |
| `MonitorLockerNetwork` | Operator | Keep lockers working |

## Common mistakes

- Putting internal components in the black box. If a feature names a technology, such as a database, it belongs to the design.
- Use cases that describe screens or functions ("Press the OK button"). Write the actor's goal.
- Forgetting non-human actors. External systems, such as the SMS gateway, are actors too.
- Ports on actors with the same direction as the system port. The actor side must use the conjugated port.

## Exercise

Start from a copy of `PH01_Context.sysml`, or work in [`exercise/S2_Exercise.sysml`](exercise/S2_Exercise.sysml).

1. Carriers must be able to cancel a booking before the courier deposits the parcel. Add a use case definition `CancelBooking` with the subject, actor and objective.
2. ParcelHub plans to let building managers see the lockers in their building. Add a `BuildingManager` actor and a `ViewLockerStatus` use case.
3. Add both use cases to a context part.

A solution is in [`solution/S2_Solution.sysml`](solution/S2_Solution.sysml).

## Go deeper

- Part 1 modules [F5](../../part1-fundamentals/F5-connections-and-interfaces/README.md) and [F6](../../part1-fundamentals/F6-behaviour/README.md)
- Module [S3](../S3-requirements/README.md), which turns the use cases into requirements
