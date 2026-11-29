# Reference design: temperature-controlled compartments

This is one design among many good ones. Read it after you hand in your own, and compare the decisions, not the names.

## Files

| File | Step | Holds |
|---|---|---|
| `S9_1_Context.sysml` | 1 | The grocery chain, two use cases and the extended black box |
| `S9_2_Requirements.sysml` | 2 | SN-06 and SR-09 to SR-13 |
| `S9_3_Interfaces.sysml` | 4 | Messages, ports and interfaces |
| `S9_4_Behaviour.sysml` | 5 | The lifecycles of a chilled parcel and of a cached code, and the way of the alert |
| `S9_5_Architecture.sysml` | 3 | The temperature monitor, the cold chain service and the wiring |
| `S9_6_Deployment.sysml` | 6 | Refrigeration as a variation, and two configurations |
| `S9_7_Verification.sysml` | 7 | SWR-05, the claims and five test cases |

## Decisions

- **The locker decides that a parcel is unsafe.** The rule then works offline, like the rest of collection. If the cloud decided, a lost connection would hide a warm parcel.
- **The locker blocks the code.** `ChilledParcelLifecycle` sends `BlockCode`, and `CachedCodeLifecycle` then refuses the code. `CollectParcelFlow` needs no change, because its `ValidateCode` step asks the cache. The refusal needs no network.
- **The lifecycles have bound ports.** They declare the ports that they use as references, and the components bind them. Without the bindings, `BlockCode` would go nowhere. Each cache entry has the identity of its booking, so a block reaches one code.
- **The range is two requirements.** SR-09 and SR-10 give one limit each, in kelvin. 275.15 K is 2 °C.
- **The timeout is 14 minutes.** A breach can start 30 seconds before the reading that shows it. The estimate is 14.5 minutes, which keeps a margin on SR-11 for the time to process a reading. The locker can therefore refuse a code a little early.
- **A chilled booking is a message of its own.** Without it, a chilled parcel could get an ordinary compartment. SR-13 states the rule, and TC-13 tests it.
- **One firmware image.** The temperature monitor runs on every locker and stays idle without a cooling unit. The firmware needs 252 MiB of its 256 MiB budget.
- **Refrigeration has an abstract type.** A variation is a closed set. `ChilledLockerUnit` types the slot with the abstract `Refrigeration`, so a later design can add an option.

## Check of the claims

The values are design values and estimates. No test has run.

| Requirement | Limit | Design value |
|---|---|---|
| SR-09 | at least 275.15 K | 276.15 K, an estimate that TC-09 measures |
| SR-10 | at most 281.15 K | 280.15 K, an estimate that TC-09 measures |
| SR-11 | at most 15 min | 14.5 min, without the time to process a reading |
| SR-12 | at most 5 min | 2.25 s while online, without the MQTT transit and the event bus |
| SR-13 | Informal | TC-13 |
| SWR-05 | at most 60 s | 30 s |
| Memory | at most 256 MiB | 252 MiB |

## What the model leaves out

- `CheckTemperature` raises its events with two empty actions. The controller of the compartment in the reading receives them.
- `ValidateCode` of the case study does not name the state of a cache entry. The text says that only a valid entry is accepted.
- `waitUntilOnline` stands for the queue of the cloud connector.
- The model does not show how the fleet service finds a refrigerated compartment, or how the cold chain service finds the webhook of the chain that booked.

## Open questions

- Only 4 MiB of the firmware budget remain.
- Must the recipient get a message too when a parcel becomes unsafe?
- Who removes an unsafe parcel, and how soon? No requirement says when.
- What happens to the timer when the board restarts?
