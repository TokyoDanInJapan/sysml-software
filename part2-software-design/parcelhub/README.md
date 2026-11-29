# ParcelHub case study model

ParcelHub is a network of smart parcel lockers. Courier companies book a compartment through an API. A courier puts the parcel in the locker, and the recipient gets a pickup code by SMS. The recipient enters the code on the locker touchscreen and the door opens.

ParcelHub is a software-based system. Most of its function is in software that runs in three places:

- **Locker firmware** on an embedded board in each locker. It runs the touchscreen, checks pickup codes and drives the door locks. It must work when the network is down.
- **Cloud services** in a container platform. They handle bookings, pickup codes, notifications and the connection to every locker.
- **An operator portal** in a web browser, for staff who monitor the network.

## Model files

Each file holds one top-level package, which is one view of the system. Part 2 modules introduce the files in this order.

| File | Package | View | Module |
|---|---|---|---|
| `models/PH00_Foundation.sysml` | `ParcelHubFoundation` | Shared base definitions and metadata | S1 |
| `models/PH01_Context.sysml` | `ParcelHubContext` | Black-box system, actors, use cases | S2 |
| `models/PH02_Requirements.sysml` | `ParcelHubRequirements` | Stakeholder needs, system requirements, templates | S3 |
| `models/PH03_LogicalArchitecture.sysml` | `ParcelHubLogicalArchitecture` | Software components and their wiring | S4 |
| `models/PH04_Interfaces.sysml` | `ParcelHubInterfaces` | Messages, API ports, interfaces | S5 |
| `models/PH05_Behaviour.sysml` | `ParcelHubBehaviour` | Workflows and state machines | S6 |
| `models/PH06_Deployment.sysml` | `ParcelHubDeployment` | Platforms, allocation, variants | S7 |
| `models/PH07_Verification.sysml` | `ParcelHubVerification` | Software requirements, satisfaction, test cases | S8 |

## Package dependencies

An arrow means "imports or refers to". There are no cycles.

```text
                      ParcelHubFoundation
                               ^
                               |
                      ParcelHubInterfaces  <------------------+
                         ^          ^                         |
                         |          |                         |
              ParcelHubContext   ParcelHubBehaviour           |
                ^        ^              ^                     |
                |        |              |                     |
 ParcelHubRequirements   +-- ParcelHubLogicalArchitecture ----+
                ^                 ^            ^
                |                 |            |
                +-- ParcelHubVerification   ParcelHubDeployment
```

## Check the model

Open the repository folder in VS Code with Syside Editor. The **Problems** panel must show no errors or warnings for the files in `part2-software-design/parcelhub`.

## What the model leaves out

The case study stays small enough to teach. A real design needs more:

- Duplicate and reordered reports. The events carry the time at which they happened, but no model says how to handle a report that arrives twice.
- The clock of a locker. A code expires offline by the clock of the locker, and no model limits the drift.
- Transport. The computed delays leave out MQTT, the event bus and retries. SR-03 applies while the locker is online.
- Proof of salted hashes. The design states that the stores keep only hashes. TC-07 inspects the salts.
- The audit log of module S4 delays each event until it is written. The model has the delay, and no acknowledgement message.

## Companion courses

The [UML course](https://github.com/TokyoDanInJapan/uml-software) and the [RDF course](https://github.com/TokyoDanInJapan/rdf-software) model the same system with the same design values. The UML course [lists the differences](https://github.com/TokyoDanInJapan/uml-software/blob/main/part2-software-design/parcelhub/README.md#differences-from-the-companion-courses).

## Key design values

The design attributes in `PH03_LogicalArchitecture.sysml` give these results against the system requirements:

| Requirement | Limit | Design value | How the model computes it |
|---|---|---|---|
| SR-02 Code validity | at most 72 h | 72 h | `AccessCodeService::codeValidity`, which also sets the timeout of `ParcelLifecycle` |
| SR-03 Notification delay | at most 60 s | 20.6 s | Sum of service processing times and SMS dispatch delay |
| SR-04 Door open latency | at most 2 s | 1.02 s | UI + access control + compartment manager + door actuation |
| SR-05 Offline operation | at least 24 h | 72 h | `CodeCache::retention` |
| SR-06 API availability | at least 0.995 | about 0.9984 | Product of gateway, booking service and database availability |
| SR-07 No clear-text codes | true | true | Both code stores keep hashes only |
