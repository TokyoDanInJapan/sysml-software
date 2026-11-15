# S3: Software requirements and quality attributes

Good software requirements are measurable. In SysML v2, a requirement is a constraint on a subject, so a tool can check it against a design. This module shows how to write stakeholder needs and system requirements for ParcelHub, how to turn quality attributes such as latency and availability into formal constraints, and how to trace requirements to their source. It walks through `PH02_Requirements.sysml`.

## Learning objectives

After this module, you can:

- Separate stakeholder needs from system requirements.
- Write functional requirements, quality-attribute requirements and constraints as `requirement def` elements.
- Express a quality attribute as a formal constraint with quantities and units.
- Write reusable requirement templates and specialise them.
- Group requirements into a specification and record derivation links.

## Kinds of requirements

| Kind | Example | How to model it |
|---|---|---|
| Stakeholder need | "Recipients want to collect a parcel in less than one minute." | `requirement def` with a `stakeholder` and a `doc`. No formal constraint. |
| Functional requirement | "A valid code opens only the correct compartment." | `requirement def` with an informal `require constraint` in natural language. |
| Quality attribute | "Unlock within 2 seconds." | `requirement def` with a formal `require constraint` on a black-box attribute. |
| Design constraint | "Do not store pickup codes in clear text." | `requirement def` with a Boolean constraint. |

## Stakeholder needs

Stakeholder needs record what people want, in their own words. They name the stakeholder with the `stakeholder` keyword. They are the source for system requirements, and they are rarely checkable on their own.

```sysml
requirement def <'SN-01'> QuickCollection {
    doc /* Recipients want to collect a parcel in less than one minute, at any time of day. */
    subject hub : ParcelHubSystem;
    stakeholder recipient : Recipient;
}
```

The short name `<'SN-01'>` is the requirement identifier. Use quotation marks because the identifier contains a hyphen.

## Measurable system requirements

A system requirement constrains a property of the black box. The black box in `PH01_Context.sysml` declares the property, and the requirement sets the limit.

Many quality attributes follow one of a few patterns, such as "at most" or "at least". Write each pattern once, as a template (module [F7](../../part1-fundamentals/F7-requirements/README.md)):

```sysml
requirement def MaximumDuration {
    doc /* The value of {measured} must not be more than {limit}. */
    attribute measured :> ISQ::duration;
    attribute limit :> ISQ::duration;
    require constraint {
        measured <= limit
    }
}
```

Then specialise the template for each requirement. The specialisation binds the template parameters to the subject:

```sysml
requirement def <'SR-04'> DoorOpenLatency specializes MaximumDuration {
    doc /* The system shall unlock the compartment within 2 seconds after a valid code is entered. */
    subject hub : ParcelHubSystem;
    attribute :>> measured = hub.doorOpenLatency;
    attribute :>> limit = 2 [SI::s];
}
```

Units come from the ISQ and SI libraries (module [F4](../../part1-fundamentals/F4-attributes-and-annotations/README.md)). The tool converts units when it compares values, so `72 [SI::h]` and a value in seconds compare correctly.

## Ratios and assumptions

Availability is a ratio, not a quantity with a unit. The `MinimumRatio` template uses `Real` and an assumption. An assumption states when the requirement applies. If the assumption is false, the requirement is not applicable.

```sysml
requirement def MinimumRatio {
    attribute measured : Real;
    attribute limit : Real;
    assume constraint {
        limit >= 0 and limit <= 1
    }
    require constraint {
        measured >= limit
    }
}
```

## Functional requirements and design constraints

Some requirements are hard to formalise. Write them in natural language inside the constraint, with `language "English"`. A reviewer or a test checks them.

```sysml
requirement def <'SR-01'> CollectWithCode {
    doc /* The system shall open the correct compartment when a recipient enters a valid pickup code. */
    subject hub : ParcelHubSystem;
    require constraint {
        language "English"
        /* A valid code opens only the compartment that holds the parcel for that code. */
    }
}
```

A design constraint often becomes a Boolean expression:

```sysml
requirement def <'SR-07'> NoClearTextCodes {
    subject hub : ParcelHubSystem;
    require constraint {
        not hub.codesStoredInClear
    }
}
```

## The requirement specification

Group the system requirements into one specification. Each nested requirement binds its subject to the subject of the parent by default.

```sysml
requirement def <'SRS'> SystemRequirementSpecification {
    subject hub : ParcelHubSystem;
    requirement : CollectWithCode;
    requirement : CodeValidityPeriod;
    requirement : NotificationDelay;
    requirement : DoorOpenLatency;
    requirement : OfflineOperation;
    requirement : ApiAvailability;
    requirement : NoClearTextCodes;
}
```

A design then needs only one `satisfy` relationship for the whole specification (module S8).

## Trace to stakeholder needs

Record which need each system requirement comes from. A `dependency` is the simplest trace link. Put the links in a separate package, so that the requirements stay readable.

```sysml
package Derivation {
    private import StakeholderNeeds::*;
    private import SystemRequirements::*;

    dependency sr04FromSn01 from DoorOpenLatency to QuickCollection;
    dependency sr05FromSn03 from OfflineOperation to DependableService;
}
```

A script can read these links and print a traceability matrix. Check that every need has at least one system requirement, and that every system requirement comes from a need.

## The ParcelHub system requirements

| ID | Name | Kind | Limit |
|---|---|---|---|
| SR-01 | CollectWithCode | Functional | Informal |
| SR-02 | CodeValidityPeriod | Security | At most 72 h |
| SR-03 | NotificationDelay | Performance | At most 60 s |
| SR-04 | DoorOpenLatency | Performance | At most 2 s |
| SR-05 | OfflineOperation | Reliability | At least 24 h |
| SR-06 | ApiAvailability | Availability | At least 0.995 |
| SR-07 | NoClearTextCodes | Security | Boolean |

## Common mistakes

- Requirements that name a design element, such as "The Redis cache shall...". At system level, constrain the black box. Component-level requirements come later (module S8).
- Limits without units. Write `2 [SI::s]`, not `2`.
- Copying the same constraint into many requirements. Write a template.
- One requirement that holds several limits. Split it, so that each limit can pass or fail on its own.

## Exercise

Work in [`exercise/S3_Exercise.sysml`](exercise/S3_Exercise.sysml).

1. Carriers need a fast booking API. Add a stakeholder need `SN-05 FastBooking`.
2. Add a black-box attribute `bookingResponseTime` to a specialisation of `ParcelHubSystem`.
3. Add `SR-08 BookingResponseTime`: the Carrier API shall respond within 500 ms. Specialise the `MaximumDuration` template.
4. Add a dependency from SR-08 to SN-05.

A solution is in [`solution/S3_Solution.sysml`](solution/S3_Solution.sysml).

## Go deeper

- Part 1 modules [F4](../../part1-fundamentals/F4-attributes-and-annotations/README.md) and [F7](../../part1-fundamentals/F7-requirements/README.md)
- Module [S8](../S8-verification/README.md), which verifies these requirements
