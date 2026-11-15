# F6: Actions, successions and state machines

SysML v2 describes behaviour in two complementary ways. **Actions** describe what a system does as a flow of steps, like a workflow, a request handler or a batch job. **States** describe how a system reacts to events over time, like a session lifecycle or a connection state machine. Parts then **perform** actions and **exhibit** states. This module models an order-processing workflow, a service lifecycle and a login session.

## Learning objectives

After this module, you can:

- Define actions with `in` and `out` parameters and order steps with `first start` and `then`.
- Use `fork`, `join`, `if`/`else`, `for` loops and `assign`.
- Define state machines with `entry`, `do` and `exit` behaviour.
- Write transitions with triggers, guards and effects: `accept ... via ... if ... do ... then`.
- Use `accept when`, `accept after`, `send ... via` and `parallel` states, and attach behaviour to parts.

## Concepts

### Action definitions and parameters

An **action definition** is a reusable behaviour with typed parameters. It is close to a function signature.

```sysml
action def ChargeCard {
    in item order : Order;
    out item receipt : Receipt;
}
```

| SysML v2 | Software analogue | Where the analogy breaks |
|---|---|---|
| `action def` | Function, use-case handler, workflow step | Steps can run in parallel and wait for events |
| `in` / `out` parameter | Argument and return value | An action can have many outputs |
| Succession (`then`) | Statement order | Successions form a graph, not a list |
| `state def` | State machine, lifecycle | A state can itself contain actions and parallel regions |
| `perform` / `exhibit` | Method that a class implements | The behaviour is a usage that you can refine |

### Successions

Inside an action, `first start;` marks the beginning. Each `then` says which step comes next.

```sysml
action def ProcessOrder {
    in item customerOrder : Order;

    first start;
    then action validate : ValidateOrder {
        in item redefines order = customerOrder;
    }
    then action recordAudit;
}
```

The step `validate` is a usage of `ValidateOrder`. It binds its input parameter to the parameter of the enclosing action.

### Decisions, forks and loops

`if` and `else` choose one branch:

```sysml
then if validate.accepted {
    action fulfil : FulfilOrder { ... }
} else {
    action reject : RejectOrder { ... }
}
```

`fork` starts several steps in parallel, and `join` waits for all of them:

```sysml
first start;
then fork;
    then reserve;
    then charge;
action reserve : ReserveStock { ... }
    then j;
action charge : ChargeCard { ... }
    then j;
join j;
then action confirm : SendConfirmation { ... }
```

`for` repeats a body for each element of a collection. `assign` gives a new value to a feature:

```sysml
then for o in orders {
    ref item lastReceipt : Receipt;
    action charge : ChargeCard {
        in item redefines order = o;
    }
    then assign lastReceipt := charge.receipt;
}
```

### State definitions

A **state definition** describes the states of something and the transitions between them. Use `first start` to name the initial state.

```sysml
state def LoginSession {
    attribute failedAttempts : Integer default 0;
    attribute maxAttempts : Integer default 5;
    ref port client;

    first start
        then loggedOut;

    state loggedOut;
        accept LoginRequest via client
        if failedAttempts < maxAttempts
        then active;

    state active {
        entry send new SessionStatus("active") via client;
        do action refreshToken;
        exit send new SessionStatus("closed") via client;
    }
        accept Logout via client then loggedOut;
        accept after 15 [SI::minute] then loggedOut;
}
```

- `entry` runs when the state starts. `exit` runs when it ends. `do` runs while the state is active.
- A transition follows the state that it leaves.
- `accept LoginRequest via client` is the **trigger**. It waits for an item of that type on the port.
- `if ...` is the **guard**. The transition fires only if the guard is true.
- `do send ... via ...` is the **effect**. It runs when the transition fires.
- `then active` is the **target** state.

### Time and change triggers

- `accept after 15 [SI::minute]` fires a fixed time after the state starts. Use it for timeouts.
- `accept when errorRate > 0.05` fires when the condition becomes true. Use it to react to monitored values.

### Parallel states

A `parallel` state has regions that are all active at the same time. Each region has its own initial state.

```sysml
state running parallel {
    state health { first start then healthy; ... }
    state scaling { first start then normal; ... }
}
```

A running service is then, for example, `healthy` and `scaledOut` at the same time.

### Behaviour on parts

A part **performs** actions and **exhibits** states:

```sysml
part def OrderService {
    perform action handleOrder : SWF6_Actions::ProcessOrder;
    exhibit state lifecycle : ServiceInstance;
}
```

## Worked example

Open [`models/SWF6_Actions.sysml`](models/SWF6_Actions.sysml) and [`models/SWF6_States.sysml`](models/SWF6_States.sysml).

1. In `ProcessOrder`, follow the successions from `start` to `recordAudit`.
2. In `FulfilOrder`, find the fork and the join. `reserve` and `charge` run in parallel.
3. In `NightlyInvoiceRun`, find the loop and the assignment.
4. In `ServiceInstance`, find the parallel state `running` and its two regions.
5. In `LoginSession`, list every transition with its trigger, guard and target.
6. Write a scenario of five events for `LoginSession`, for example two failed logins, a successful login and a timeout. Trace it by hand in a table with the columns Event, Guard, Current state and Next state.

## Common mistakes

- Forgetting `first start`, so that the action or state machine has no defined beginning.
- Writing a transition before the state that it leaves. A transition belongs to the state above it.
- Using `accept when` for an event that arrives through a port. Use `accept SomeEvent via port`.
- Forgetting the `join`, so that the steps after a fork start before all branches finish.
- Modelling a lifecycle as an action. If the system waits for events between steps, use a state machine.

## Exercise

Start from [`models/SWF6_Exercise_Challenge.sysml`](models/SWF6_Exercise_Challenge.sysml). It describes a background job in a job scheduler.

1. Complete `JobLifecycle`. A job starts `queued`. On `Dispatch`, it moves to `running`. On `Cancel`, it moves to `cancelled`.
2. In `running`, start a timer on entry and stop it on exit. On `Completed`, move to `succeeded`. On `Failed`, or after 10 minutes, move to `failed`.
3. From `failed`, return to `queued` while `retries < maxRetries`. Otherwise, move to `deadLetter`.
4. Complete `RunJob`. First fetch the input. Then compute and write the log in parallel. Then store the result.
5. Make `JobWorker` perform `RunJob` and exhibit `JobLifecycle`.

The solution is in [`models/SWF6_Exercise_Solution.sysml`](models/SWF6_Exercise_Solution.sysml).

## Further reading

- Module [S2](../../part2-software-design/S2-context-and-use-cases/README.md) writes use case steps as successions.
- Module [S6](../../part2-software-design/S6-behaviour/README.md) models software workflows and lifecycles and links them to components.
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/)
- [SysML v2 release repository](https://github.com/Systems-Modeling/SysML-v2-Release), with example models and the standard library source
