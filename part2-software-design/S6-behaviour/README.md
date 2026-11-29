# S6: Software behaviour: workflows and lifecycles

Software behaviour comes in two main shapes. A **workflow** is a sequence of steps with decisions, such as "check the code, then open the door". A **lifecycle** is how an object reacts to events over time, such as a compartment that goes from available to reserved to occupied. SysML v2 models workflows with action definitions and lifecycles with state definitions. Components then perform the workflows and exhibit the lifecycles. This module walks through `PH05_Behaviour.sysml`.

## Learning objectives

After this module, you can:

- Refine a use case into a component workflow with action definitions.
- Use parameters, decisions, `fork` and `join` in a workflow.
- Model an object lifecycle as a state machine that reacts to messages at ports.
- Use time events, entry and exit actions, and parallel regions.
- Attach behaviour to components with `perform action` and `exhibit state`.
- Choose between a workflow and a state machine for a given behaviour.

## Workflow or state machine

| Question | Use a workflow (`action def`) | Use a state machine (`state def`) |
|---|---|---|
| What drives the behaviour? | The behaviour runs from start to end | Events arrive in any order |
| How long does it last? | Short: one request or one job | Long: the life of an object |
| What matters most? | The order of steps and the data passed between them | Which events are allowed in each state |
| ParcelHub example | Collect a parcel at the locker | The lifecycle of a compartment |

## From use case to workflow

The `CollectParcel` use case in module S2 describes the recipient's view. The `CollectParcelFlow` workflow describes what the locker software does. It is a refinement of the use case for one component.

```sysml
action def CollectParcelFlow {
    in item entered : CodeEntered;

    first start;
    then action validate : ValidateCode {
        in item :>> code = entered;
    }
    then if validate.isValid {
        action unlock : UnlockCompartment {
            in attribute :>> compartmentNumber = validate.compartmentNumber;
        }
        then action waitForDoorClosed;
        then action reportCollection : ReportEvent;
    } else {
        action reject : ShowMessage {
            in attribute :>> text = "Code not recognised. Please try again.";
        }
    }
    then done;
}
```

Points to note:

- `in` and `out` parameters work like function parameters. Bind a step's input to an earlier output with `:>>` and `=`.
- `if` and `else` express a decision. The condition uses the output of an earlier step.
- Every step runs on the locker. The model shows that collection works offline, which is what SR-05 demands.

`ValidateCode` decomposes into smaller steps. Stop decomposing when the steps map to a function that one developer writes.

## Concurrent steps

After a deposit, the locker reports to the cloud and updates the screen at the same time. A `fork` starts both steps, and a `join` waits for both.

```sysml
then action waitForDoorClosed;
then fork;
    then reportDeposit;
    then confirmOnScreen;

action reportDeposit : ReportEvent;
    then finished;
action confirmOnScreen : ShowMessage {
    in attribute :>> text = "Parcel stored. Thank you.";
}
    then finished;

join finished;
then done;
```

In code, this can be two threads, two asynchronous tasks or two messages on a queue. The model states only that the steps are independent.

## Lifecycles as state machines

The compartment lifecycle reacts to events. Each event is an `item def`, and some events arrive through a port.

```sysml
state def CompartmentLifecycle {
    attribute compartmentNumber : Integer;
    ref port doorControl;
    ref port cloudLink;

    first start
        then available;

    state available;
        accept BookingConfirmed via cloudLink
            then reserved;
        accept FaultDetected
            then outOfService;

    state reserved;
        accept CourierAuthenticated
            do send new UnlockCommand(compartmentNumber) via doorControl
            then depositing;
        accept after 24 [SI::h]
            then available;
    // ...
}
```

Each transition has up to four parts:

| Part | Syntax | Meaning |
|---|---|---|
| Trigger | `accept BookingConfirmed via cloudLink` | The event, and the port where it arrives |
| Guard | `if failedAttempts < maxAttempts` | A condition that must be true for the transition to fire |
| Effect | `do send new UnlockCommand(compartmentNumber) via doorControl` | An action, often a message to another component |
| Target | `then depositing` | The next state |

`accept after 24 [SI::h]` is a time event. A reservation that nobody uses expires after 24 hours. `accept when` is a change event, which fires when a condition becomes true.

A timeout that a requirement limits must not be a number of its own. `ParcelLifecycle` declares `codeValidity` without a value, and the component that exhibits it binds the value:

```sysml
part def BookingService specializes Component {
    attribute codeLifetime :> ISQ::duration;
    exhibit state parcelLifecycle : ParcelHubBehaviour::ParcelLifecycle {
        attribute :>> codeValidity = codeLifetime;
    }
}
```

`CloudBackend` binds `codeLifetime` to `accessCodes.codeValidity`, which SR-02 constrains. If someone changes that value, the timeout changes with it, and the check of SR-02 sees the change.

Put a transition table in the `doc` comment, as `CompartmentLifecycle` does. Reviewers who do not read SysML can then check the logic.

## Entry, do and exit actions

```sysml
state offline {
    doc /* Codes are checked against the local cache and events are buffered. */
    do action serveFromCache;
    exit send new SyncRequest(lockerId) via cloudLink;
}
```

The `entry` action runs when the state starts. The `do` action runs while the machine is in the state. The `exit` action runs when the state ends. Here, the locker asks the cloud to synchronise as soon as it leaves the offline state.

## Parallel regions

A locker can be offline and in maintenance at the same time. The two concerns are independent, so they are parallel regions of one state.

```sysml
state running parallel {
    state connectivity {
        first start
            then online;
        state online;
            accept ConnectionLost
                then offline;
        state offline { /* ... */ }
            accept ConnectionRestored
                then online;
    }
    state service {
        first start
            then normal;
        state normal;
            accept MaintenanceRequested
                then maintenance;
        state maintenance;
            accept MaintenanceCompleted
                then normal;
    }
}
```

Without parallel regions, you need four states (online and normal, online and maintenance, and so on), and the number grows with each new concern.

## Attach behaviour to components

The components in `PH03_LogicalArchitecture.sysml` own their behaviour:

```sysml
part def LockerFirmware specializes Component {
    // ...
    perform action collectParcel : ParcelHubBehaviour::CollectParcelFlow;
    perform action depositParcel : ParcelHubBehaviour::DepositParcelFlow;
    exhibit state operatingMode : ParcelHubBehaviour::LockerOperatingMode {
        // bindings ...
    }
}

part def CompartmentController {
    attribute compartmentNumber : Integer;
    ref port doorCommands : DoorControlPort;
    ref port cloudMessages : LockerCloudPort;
    exhibit state lifecycle : ParcelHubBehaviour::CompartmentLifecycle {
        attribute :>> compartmentNumber = CompartmentController::compartmentNumber;
        ref port :>> doorControl = doorCommands;
        ref port :>> cloudLink = cloudMessages;
    }
}
```

The lifecycle declares the ports that it uses as references. The component binds them, so that a message in the state machine arrives at a real port. Two features with the same name are not bound by that name alone.

`perform` states that the component carries out the workflow. `exhibit` states that the component is always in one state of the state machine. Every compartment controller has its own lifecycle.

## From model to code

A state machine in the model maps to code in a direct way. The states become an enumeration, the events become message types, and the transitions become a function that takes the current state and an event and returns the next state. Many teams generate this function, or generate tests for it, from the model.

You can also test a state machine before you write code. Write a scenario of bookings, deposits and expiries as a table, and trace `CompartmentLifecycle` through it by hand. The trace shows events that a state does not handle.

## Common mistakes

- A state machine for a sequence that always runs in the same order. Use a workflow.
- States named after actions, such as "sendingNotification". A state is a condition that lasts, such as "occupied".
- Events with no source. Say which port each external event arrives through.
- One workflow for the whole system. Give each component its own workflows.

## Exercise

Work in [`exercise/S6_Exercise.sysml`](exercise/S6_Exercise.sysml).

1. A door can jam. Add a `DoorJammed` event. In a copy of the compartment lifecycle, add transitions from `depositing` and `collecting` to `outOfService` on that event.
2. Recipients forget parcels. Add a reminder to the parcel lifecycle. After 48 hours in `inLocker`, the machine sends a `ReminderDue` event to the notification service and moves to a new state `reminded`. From `reminded`, `ParcelCollected` leads to `collected`, and the code still expires after the full validity period.

A solution is in [`solution/S6_Solution.sysml`](solution/S6_Solution.sysml).

## Go deeper

- Part 1 module [F6](../../part1-fundamentals/F6-behaviour/README.md)
- Module [S2](../S2-context-and-use-cases/README.md), where the use case steps that these workflows refine are defined
