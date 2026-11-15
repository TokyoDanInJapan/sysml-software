# S7: Deployment, allocation and variants

The deployment view says where each software component runs. It models the execution platforms, allocates logical components to them and checks resource limits. It also models product variants, such as cloud or on-premises hosting, and selects one variant in each configuration. This module walks through `PH06_Deployment.sysml`.

## Learning objectives

After this module, you can:

- Model execution platforms, such as embedded boards, container clusters and servers.
- Allocate logical components to platforms with an allocation definition.
- Check a resource budget with an asserted constraint.
- Model deployment options with `variation` and `variant`.
- Define concrete configurations that select one variant for each option.

## Logical and physical views

Keep the logical view and the physical view separate. The logical view (module S4) says what the software does and how components connect. The physical view says what hardware and infrastructure exist. Allocation links the two.

With this separation, you can change the hosting without changing the architecture. You can also compare two deployments of the same design.

## Execution platforms

Every platform specialises `ExecutionPlatform` from `PH00_Foundation.sysml`, which gives it memory and processor attributes.

```sysml
part def EmbeddedBoard specializes ExecutionPlatform {
    doc /* ARM single-board computer inside the locker. */
    attribute :>> ramMiB = 512;
    attribute :>> cpuCores = 4;
}

part def KubernetesCluster specializes ExecutionPlatform {
    doc /* A container platform with at least three nodes for redundancy. */
    part nodes : ComputeNode [3..*];
}

part def LockerUnit {
    part computeBoard : EmbeddedBoard;
    part touchScreen;
    part doorLocks [12..60];
    part connectivity : NetworkConnection;
}
```

Model infrastructure at the level that your decisions need. ParcelHub does not model pods, namespaces or load balancers, because the course does not need them. Add them if your team must reason about them, for example to check that two replicas never share a node.

## Allocation

An allocation definition states which kinds of element can be allocated to which. Here, a software component is allocated to an execution platform.

```sysml
allocation def SoftwareDeployment {
    end part software : Component;
    end part platform : ExecutionPlatform;
}
```

Allocation usages then link specific components to specific platforms:

```sysml
allocation firmwareOnBoard : SoftwareDeployment
    allocate logical.locker to lockerUnits.computeBoard;
allocation bookingsOnHosting : SoftwareDeployment
    allocate logical.cloud.bookings to hosting;
allocation dataOnDatabase : SoftwareDeployment
    allocate logical.cloud.database to database;
```

Allocate at the level where the deployment decision is made. ParcelHub allocates the whole locker firmware to the board, because the firmware is one image. It allocates each cloud service on its own, because each service is a separate container.

## Resource budgets

Allocation lets you check resources. The locker firmware must leave half of the 512 MiB on the board free for updates and logs. An asserted constraint states that this must be true in every deployment:

```sysml
assert constraint memoryHeadroom {
    logical.locker.memoryFootprintMiB <= 256
}
```

The firmware footprint is the sum of its components, which is 240 MiB, so the constraint holds. If the UI team adds a 30 MiB font library, the constraint no longer holds, and the model shows the problem before anyone flashes a board.

## Variants

A variation definition lists the alternatives for one decision. Each alternative is a variant.

```sysml
variation part def Connectivity specializes NetworkConnection {
    doc /* Each locker unit has exactly one kind of network connection. */
    variant part lte : LteModem;
    variant part ethernet : EthernetAdapter;
}

variation part def CloudHosting specializes ExecutionPlatform {
    doc /* The back end runs in a public cloud or on the customer premises. */
    variant part publicCloud : KubernetesCluster;
    variant part onPremises : OnPremisesServer;
}
```

`CloudHosting` specialises `ExecutionPlatform`, as each of its variants does. As a result, the allocations can use a `hosting` part as their platform end.

A variation is a closed set. No other variation can specialise it to add a variant. If a later design might need another option, do not type the slot with the variation. Type it with an abstract definition that the variation specialises. This is the open-closed principle in model form. `LockerUnit` types `connectivity` with the abstract `NetworkConnection`:

```sysml
abstract part def NetworkConnection;
part def LteModem specializes NetworkConnection;
part def EthernetAdapter specializes NetworkConnection;
```

A new design can then add its own variation of `NetworkConnection` without a change to `LockerUnit`. The exercise does this for satellite connections.

A part typed by a variation definition is a placeholder for one of the variants. The `deploymentFamily` part holds the common structure, with the placeholders and all the allocations. `hosting` is typed by the variation `CloudHosting`. `connectivity` is typed by `NetworkConnection`, and each configuration selects a variation and a variant for it:

```sysml
abstract part deploymentFamily {
    part logical : ParcelHubPlatform;
    part lockerUnits : LockerUnit [1..*];
    part hosting : CloudHosting;
    part database : ManagedDatabase;
    // allocations and constraints ...
}
```

## Configurations

A configuration specialises the family and selects one variant for each placeholder by redefinition. For `connectivity`, the redefinition also narrows the type to the `Connectivity` variation:

```sysml
part cityNetwork :> deploymentFamily {
    doc /* Public lockers in a city: public cloud hosting and LTE connections. */
    part redefines hosting = hosting::publicCloud;
    part redefines lockerUnits {
        part redefines connectivity : Platforms::Connectivity = Platforms::Connectivity::lte;
    }
}

part campusNetwork :> deploymentFamily {
    doc /* Lockers inside one company campus: on-premises hosting and wired connections. */
    part redefines hosting = hosting::onPremises;
    part redefines lockerUnits {
        part redefines connectivity : Platforms::Connectivity = Platforms::Connectivity::ethernet;
    }
}
```

Both configurations inherit every allocation and the memory constraint. A tool can check each configuration on its own.

## Variants in software terms

| Software practice | SysML v2 |
|---|---|
| Build profile or target platform | `variation` on the platform, selected per configuration |
| Feature flag that changes structure | `variation` on a component, with a variant that adds or replaces parts |
| Deployment environment (test, staging, production) | One configuration part for each environment |
| Helm values file | The redefinitions in one configuration |

Use variants for decisions that change the structure or the allocation. Use ordinary attributes for decisions that only change a value, such as a timeout.

## Common mistakes

- Allocating to a platform type instead of a platform usage. Allocate to the part in the deployment, such as `hosting`, so that each configuration can redefine it.
- Mixing the logical and physical views in one part definition. The design then changes whenever the hosting changes.
- A configuration that leaves a variation unresolved. Every variation part must be redefined to one variant.
- A slot typed by a variation that might need a new option later. Type the slot with an abstract definition, because no variation can extend another.
- An allocation to a variation that does not specialise the platform type. Each variant conforms, but the allocation end is the variation itself.
- Resource figures with no source. Record in a `doc` comment whether a value is an estimate or a measurement.

## Exercise

Work in [`exercise/S7_Exercise.sysml`](exercise/S7_Exercise.sysml).

1. Some locker sites have no LTE coverage and no wired network. Add a `SatelliteModem` part definition that specialises `NetworkConnection`.
2. Add a new variation `ExtendedConnectivity` with the variants `lte`, `ethernet` and `satellite`. It must specialise `NetworkConnection`, because it cannot extend `Connectivity`.
3. Add a third configuration, `ruralNetwork`, that uses public cloud hosting. Narrow `connectivity` to `ExtendedConnectivity` and select the satellite variant.
4. The satellite modem driver needs 20 MiB. Add an asserted constraint that checks that the firmware and the driver together still fit in 256 MiB.

A solution is in [`solution/S7_Solution.sysml`](solution/S7_Solution.sysml).

## Go deeper

- Part 1 modules [F2](../../part1-fundamentals/F2-definitions-and-usages/README.md) and [F3](../../part1-fundamentals/F3-structure-and-namespaces/README.md)
- Module [S4](../S4-logical-architecture/README.md), which defines the components that this module deploys
