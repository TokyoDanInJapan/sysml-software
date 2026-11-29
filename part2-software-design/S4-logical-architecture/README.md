# S4: Logical architecture: components and layers

The logical architecture opens the black box. It shows the software components, how they compose into larger components, and how they connect. It does not say where each component runs (module S7). This module walks through `PH03_LogicalArchitecture.sysml`.

## Learning objectives

After this module, you can:

- Model software components as part definitions that specialise a common base.
- Classify components with user-defined metadata.
- Compose components into subsystems, and delegate boundary ports to internal parts with `bind`.
- Connect components with typed interfaces or with plain connections.
- Use `ref` parts for shared dependencies.
- Compute black-box properties from component values.

## Components

Every component specialises `Component` from `PH00_Foundation.sysml`. The base gives each component a processing time and a memory footprint, which the analyses in this module use.

```sysml
abstract part def Component {
    attribute processingTime :> ISQ::duration default 0 [SI::s];
    attribute memoryFootprintMiB : Integer default 0;
}
```

A concrete component adds ports, values and metadata:

```sysml
part def AccessControl specializes Component {
    @SoftwareComponent { kind = ComponentKind::firmware; technology = "Rust"; owningTeam = "Edge"; }
    doc /* Hashes the entered code, looks it up in the cache and checks its expiry. */
    port codeCheck : ~CodeCheckPort;
    port doorRequests : DoorControlPort;
    ref part cache : CodeCache;
    attribute :>> processingTime = 0.05 [SI::s];
    attribute :>> memoryFootprintMiB = 16;
}
```

## Metadata for classification

`SoftwareComponent` is a user-defined metadata definition (Part 1, module F4). It records the kind of component, the technology and the team that owns it. The `@SoftwareComponent { ... }` annotation applies it to the owning element.

Metadata does not change the meaning of the model. It gives scripts a reliable way to find and group elements. For example, a script can list every component that the Edge team owns, or every data store.

## Composition and subsystems

A subsystem is a component that owns other components. The locker firmware owns six components. Ownership means that the parts exist only as part of the firmware.

```sysml
part def LockerFirmware specializes Component {
    port touchPanel : TouchPanelPort;
    port cloudLink : LockerCloudPort;

    part ui : TouchScreenUi;
    part accessControl : AccessControl {
        ref part :>> cache = codeCache;
    }
    part codeCache : CodeCache;
    part compartmentManager : CompartmentManager {
        ref port :>> cloudMessages = cloudConnector.cloudLink;
    }
    part doorDriver : DoorDriver;
    part cloudConnector : CloudConnector;

    bind touchPanel = ui.panel;
    bind cloudLink = cloudConnector.cloudLink;

    interface : CodeCheckInterface connect ui.codeCheck to accessControl.codeCheck;
    interface : DoorRequestInterface connect accessControl.doorRequests to compartmentManager.requests;
    interface : DoorControlInterface connect compartmentManager.doors to doorDriver.control;
    connect cloudConnector to codeCache;
}
```

Three patterns appear here:

- **Delegation.** `bind touchPanel = ui.panel` states that the boundary port of the firmware is the port of the UI component. Messages that arrive at the firmware boundary go to the UI.
- **Typed interfaces.** The `interface` usages use the contracts from `PH04_Interfaces.sysml`. Module S5 explains them.
- **Plain connections.** `connect cloudConnector to codeCache` records a dependency before its contract is designed. Replace it with a typed interface when the contract matters.

## Shared dependencies with ref parts

`AccessControl` needs the code cache, but it does not own the cache. The `ref part cache` feature is a reference. The firmware binds it to its own `codeCache` part. This is the model equivalent of dependency injection. The firmware creates the cache once, and several components can refer to it.

## The cloud back end

The cloud back end follows the same patterns. Its services communicate in two ways:

- **Synchronous calls**, as plain connections: `connect gateway to bookings`.
- **Asynchronous events**, as interfaces of type `EventChannel` or `PickupChannel` between publisher and subscriber ports.

```sysml
interface : EventChannel connect fleet.fleetEvents to bookings.fleetEvents;
interface : EventChannel connect bookings.events to accessCodes.bookingEvents;
interface : PickupChannel connect accessCodes.pickupMessages to notifications.pickupMessages;
interface : EventChannel connect accessCodes.codeEvents to fleet.codeEvents;
```

Read the chain from top to bottom. A locker reports a deposit. The booking service updates the parcel. The access code service issues a code. It sends the code to the notification service, which tells the recipient, and the hash to the fleet service, which sends it to the locker. The code has a channel of its own, so a new subscriber to `codeEvents` never receives a code.

## Layers and packages

Packages group definitions by subsystem: `LockerSoftware`, `CloudServices` and `Clients`. Packages are namespaces. They do not create runtime structure. The runtime structure comes from part usages.

If your architecture has layers, such as presentation, domain and infrastructure, you can use a package for each layer. Use metadata instead if one component can belong to several groupings.

## The white-box design

`ParcelHubPlatform` specialises the black box from module S2. It inherits the boundary ports and attributes, adds the subsystems and binds everything together.

```sysml
part def ParcelHubPlatform specializes ParcelHubContext::ParcelHubSystem {
    part locker : LockerSoftware::LockerFirmware;
    part cloud : CloudServices::CloudBackend;
    part operatorPortal : Clients::OperatorPortal;

    bind carrierApi = cloud.carrierApi;
    bind touchPanel = locker.touchPanel;

    interface lockerLink : LockerCloudInterface connect locker.cloudLink to cloud.lockers;

    attribute :>> doorOpenLatency = locker.unlockLatency;
    attribute :>> apiAvailability = cloud.availability;
}
```

## Computed properties

The design computes each black-box attribute from component values. These expressions are the architecture analysis.

```sysml
// In LockerFirmware: the unlock path runs on the locker, with no cloud round trip
attribute unlockLatency :> ISQ::duration =
    ui.processingTime + accessControl.processingTime +
    compartmentManager.processingTime + doorDriver.actuationTime;

// In CloudBackend: services in series multiply their availability
attribute availability : Real =
    gateway.availability * bookings.availability * database.availability;
```

The values give an unlock latency of 1.02 s and an API availability of about 0.9984. Both meet the system requirements. If a team changes a value, the totals change with it, and module S8 shows which requirements the change breaks.

The logical view shows one representative locker, so the expressions stay simple. The deployment view sets the number of lockers.

## Common mistakes

- One giant part definition. Split it into components with clear responsibilities and ports.
- Connections between parts with no ports, kept for ever. A plain connection is a placeholder.
- Owning a shared resource twice. Use a `ref` part and bind it.
- Hard-coding a computed value. If a value depends on other values, write the expression.

## Exercise

Work in [`exercise/S4_Exercise.sysml`](exercise/S4_Exercise.sysml).

Security wants an audit log of every booking and of the issue of every code. The log keeps the hash of a code, never the code. Each event waits until the log has written it, so the log is a stage on the notification path.

1. Add an `AuditLogService` component with `SoftwareComponent` metadata. It subscribes to the booking events and to the code events.
2. Add an `AuditedCloudBackend` that specialises `CloudBackend` and owns the new service.
3. Connect the new service to the publishers with `EventChannel` interfaces.
4. The audit log adds 0.05 s to the notification path. Redefine `notificationDelay` to include it, and check the result against SR-03. `CloudBackend` gives `notificationDelay` as a `default` value for this reason. A value given with `=` is bound, and a specialisation cannot replace it.

A solution is in [`solution/S4_Solution.sysml`](solution/S4_Solution.sysml).

## Go deeper

- Part 1 modules [F2](../../part1-fundamentals/F2-definitions-and-usages/README.md), [F3](../../part1-fundamentals/F3-structure-and-namespaces/README.md) and [F4](../../part1-fundamentals/F4-attributes-and-annotations/README.md)
- Module [F8](../../part1-fundamentals/F8-analysis/README.md), for value roll-ups
