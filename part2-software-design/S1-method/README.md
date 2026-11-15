# S1: A modelling method for software systems

A useful software model answers specific design questions, and each question belongs to one view. This module gives you a small set of views, shows which SysML v2 constructs each view uses, and explains how to organise the views into packages that a team can review in Git. It also introduces the ParcelHub case study that the rest of Part 2 builds on.

## Learning objectives

After this module, you can:

- Explain what a SysML v2 model adds to code, diagrams and tickets in a software project.
- Map common software design concepts to SysML v2 constructs, and say where the mapping is not exact.
- Organise a model into views, one package per view, with dependencies in one direction.
- Use the black-box and white-box pattern to separate the specification from the design.
- Decide how much detail to model.

## Why model a software system

Code shows how the software works. It does not show why, or how the parts fit together across processes, devices and teams. A SysML v2 model fills that gap:

- **One language for the whole system.** Firmware, cloud services, hardware and people appear in one model with one set of rules.
- **Traceability.** A requirement links to the components that satisfy it and to the tests that verify it.
- **Analysis.** Latency budgets, availability, memory use and other quality attributes are expressions that a tool evaluates.
- **Review like code.** The textual notation lives in Git. Changes go through pull requests and diffs, as module [F0](../../part1-fundamentals/F0-setup/README.md) shows.

## Views

Each view answers a set of questions. The table lists the views that Part 2 uses.

| View | Questions it answers | Main constructs | ParcelHub file | Module |
|---|---|---|---|---|
| Context | Who uses the system? What external systems does it talk to? What must it achieve for them? | `part def` for the system and actors, `port`, `use case def` | `PH01_Context.sysml` | S2 |
| Requirements | What must the system do, how well, and under which constraints? | `requirement def`, `require constraint`, `dependency` | `PH02_Requirements.sysml` | S3 |
| Logical architecture | Which software components exist? How do they depend on each other? | `part def`, composition, `bind`, `connect`, metadata | `PH03_LogicalArchitecture.sysml` | S4 |
| Interfaces and data | What are the API contracts? Which messages cross each boundary? | `item def`, `attribute def`, `port def`, `interface def`, `flow` | `PH04_Interfaces.sysml` | S5 |
| Behaviour | What does each component do, in which order? How does it react to events? | `action def`, `state def`, `perform`, `exhibit` | `PH05_Behaviour.sysml` | S6 |
| Deployment | Where does each component run? Which product configurations exist? | `allocation def`, `allocate`, `variation`, `variant` | `PH06_Deployment.sysml` | S7 |
| Verification | Does the design meet the requirements? How do we prove it? | `satisfy`, `verification def`, `verify` | `PH07_Verification.sysml` | S8 |

You do not need every view for every system. Start with context and requirements. Add the other views when they help you make or check a decision.

## Mapping software concepts to SysML v2

| Software concept | SysML v2 construct | Notes |
|---|---|---|
| Component, service, module | `part def` | A part definition is a type. A part usage is the role it plays inside a larger part. |
| Component instance in a deployment | `part` usage | Multiplicity states how many instances exist, for example `[3..*]`. |
| Inheritance | `specializes` (`:>`) | Specialisation also applies to usages, not only to types. |
| Override | `redefines` (`:>>`) | Use it to set a value or narrow a type in a subtype. |
| Dependency injection, shared reference | `ref part` | The referenced part is not owned, so it is not created or destroyed with the owner. |
| API contract | `port def` | Directions are `in` and `out`, seen from the side that owns the port. |
| Client side of an API | conjugated port `~PortDef` | Conjugation reverses every direction. |
| Message, DTO, event payload | `item def` | Use `attribute def` for pure values with no identity, such as an amount or a date. |
| Connection between two components | `interface def`, `interface`, `flow` | An interface connects ports and carries flows of messages. |
| Function, operation, workflow | `action def` | Parameters are `in` and `out` features. |
| Object lifecycle, protocol state machine | `state def` | Transitions react to messages that arrive at ports. |
| Deployment of a container to a node | `allocation def`, `allocate` | Allocation links the logical view to the physical view. |
| Build-time feature flag, product variant | `variation`, `variant` | A configuration selects one variant by redefinition. |
| Non-functional requirement | `requirement def` with `require constraint` | Make it measurable with quantities, such as `2 [SI::s]`. |
| Annotation, decorator | `metadata def` and `@Metadata` | Scripts can read metadata to generate catalogues and reports. |

The mapping is a guide, not an equivalence. A `part def` is not a class in a programming language. It has no methods, and its features describe structure and values, not memory layout. Model the design decisions, and leave implementation detail to the code.

## Organise the model

Use one top-level package for each view. Keep dependencies in one direction, from the more detailed views to the more abstract ones. The ParcelHub dependency diagram is in the [case study README](../parcelhub/README.md).

```sysml
package ParcelHubLogicalArchitecture {
    private import ParcelHubFoundation::*;
    private import ParcelHubInterfaces::Ports::*;
    private import ParcelHubInterfaces::Interfaces::*;
    // ...
}
```

Follow these rules:

- Use `private import`, so that each package exports only its own elements (module [F3](../../part1-fundamentals/F3-structure-and-namespaces/README.md)).
- Put shared base definitions and metadata in a foundation package that all views import.
- Prefix the names of top-level packages with the system name, so that they do not clash with other models in the same workspace.

## Black box and white box

Specify the system as a black box first. Then design a white box that specialises it. The requirements constrain the black box, and the white box inherits them.

```sysml
// PH01: the specification
part def ParcelHubSystem {
    port carrierApi : CarrierApi;
    attribute doorOpenLatency :> ISQ::duration;
}

// PH03: the design
part def ParcelHubPlatform specializes ParcelHubContext::ParcelHubSystem {
    part locker : LockerSoftware::LockerFirmware;
    part cloud : CloudServices::CloudBackend;
    bind carrierApi = cloud.carrierApi;
    attribute :>> doorOpenLatency = locker.unlockLatency;
}
```

The requirements refer only to the black box. Any design that specialises the black box can then claim to satisfy them. You can compare two candidate designs against the same requirements.

## How much to model

Model enough to make, check or communicate a decision. These guidelines help:

- Model every component that a team owns or deploys. Do not model classes and functions.
- Model every message that crosses a process or network boundary. Model the fields that the design depends on, not the full schema.
- Model a state machine when the order of events matters, for example for a door lock or a payment.
- Give a quality attribute a value as soon as someone can estimate it. Replace the estimate with a measured value later.

## The ParcelHub case study

Read the [case study README](../parcelhub/README.md) before you continue. It describes the system and lists the model files.

## Common mistakes

- Modelling the code structure. If the model changes every time someone refactors a class, it is too detailed.
- Mixing the specification and the design in one part definition. You then cannot tell what is required from what is chosen.
- Packages that import each other in a cycle. Move the shared elements to a lower package.
- Requirements without numbers. "Fast" and "highly available" cannot be checked.

## Exercise

Choose a software system that you know well.

1. Write the system name and one sentence about its purpose.
2. Copy the view table above and, for each view, write two questions that your team asks about the system.
3. Mark the views that would give the most value in the next three months.
4. Sketch the package names and their dependencies, as in the ParcelHub dependency diagram.

There is no single correct answer. Compare your table with a colleague's table and discuss the differences.

## Go deeper

- Part 1 modules [F2](../../part1-fundamentals/F2-definitions-and-usages/README.md) and [F3](../../part1-fundamentals/F3-structure-and-namespaces/README.md)
- Module [F7](../../part1-fundamentals/F7-requirements/README.md), for requirements whose subject is a black box
