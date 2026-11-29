# S8: Traceability and verification

A model earns its keep when someone checks its claims. This module closes the loop. It derives software requirements from the system requirements, records which design elements satisfy them and defines the tests that verify them. It walks through `PH07_Verification.sysml`.

## Learning objectives

After this module, you can:

- Derive component-level software requirements from system requirements.
- Record satisfaction claims with `satisfy`.
- Define test cases with `verification def`, an objective and a verdict.
- Plan a test campaign that binds test cases to the system under test.
- Check a satisfaction claim against the design values.

## The trace chain

ParcelHub traces requirements to design elements and tests. Each link is an explicit model element. The base model does not test every requirement: TC-03 comes in the exercise, and no test covers the expiry of codes or the availability of the API.

```text
Stakeholder need     SN-01 QuickCollection
      ^  dependency
System requirement   SR-04 DoorOpenLatency          (subject: ParcelHubSystem)
      ^  dependency
Software requirement SWR-02 UnlockPathBudget        (subject: LockerFirmware)
      ^  satisfy                     ^  verify
Design element       LockerFirmware          Test case  TC-04 DoorOpenLatencyTest
```

With this chain, a reviewer or a tool can answer questions such as "Which tests must we run again if SR-04 changes?" and "Which needs have no verified requirement yet?".

## Software requirements

A software requirement constrains one component. It often splits a system budget between components and keeps a margin. SR-04 allows 2 seconds. SWR-02 gives the locker firmware 1.5 seconds, which leaves 0.5 seconds for the hardware and for growth.

```sysml
requirement def <'SWR-02'> UnlockPathBudget specializes MaximumDuration {
    doc /* The locker firmware shall unlock a door within 1.5 seconds of a valid code, leaving a margin on SR-04. */
    subject firmware : LockerFirmware;
    attribute :>> measured = firmware.unlockLatency;
    attribute :>> limit = 1.5 [SI::s];
}

dependency swr02FromSr04 from UnlockPathBudget to DoorOpenLatency;
```

The subject is now a design element, `LockerFirmware`, so the requirement lives with the design and not with the system requirements.

## Satisfaction claims

A `satisfy` relationship claims that a design element meets a requirement. The claim can be wrong, and that is the point. A review or a test checks it.

```sysml
package Satisfaction {
    part parcelHubDesign : ParcelHubPlatform {
        satisfy requirement : SystemRequirementSpecification;
    }

    part lockerFirmwareDesign : LockerFirmware {
        satisfy requirement : UnlockPathBudget;
    }
}
```

One `satisfy` covers the whole system specification, because the specification groups all the system requirements (module S3). The subject of each requirement binds to the part that satisfies it.

Keep the claims in a separate package. The design packages then stay free of verification concerns, and reviewers find all the claims in one place.

## Test cases

Some requirements cannot be checked by evaluating expressions. A functional requirement needs a test, and a performance estimate needs a measurement. A `verification def` describes such a test.

```sysml
verification def <'TC-04'> DoorOpenLatencyTest {
    doc
    /* Hardware-in-the-loop test on a locker unit. Enter 100 valid codes
     * and measure the time from the last key press to the lock release.
     */
    subject locker : LockerFirmware;
    objective latencyObjective {
        verify requirement budget : SoftwareRequirements::UnlockPathBudget;
    }

    attribute worstMeasuredLatency :> ISQ::duration;

    first start;
    then action provisionTestCodes;
    then action enterCodesAndMeasure;
    then action collectLogs;
    then done;

    return verdict : VerdictKind =
        if worstMeasuredLatency <= latencyObjective.budget.limit ? VerdictKind::pass else VerdictKind::fail;
}
```

The parts are:

- **Subject**: what the test exercises.
- **Objective**: the requirements that the test verifies, with `verify`.
- **Steps**: the test procedure, as actions with successions.
- **Limit**: the verdict reads the limit from the requirement, through the objective. The number is in one place.
- **Verdict**: `pass`, `fail`, `inconclusive` or `error`, from the `VerificationCases` library.

The subject of the verified requirement must match the subject of the test. TC-04 tests the firmware, so it verifies SWR-02, which has the firmware as its subject. SR-04 is covered through the dependency from SWR-02.

## Test campaign

A test campaign binds each test case to the system under test for one release:

```sysml
part releaseTestCampaign {
    part systemUnderTest : ParcelHubPlatform;

    verification doorLatencyRun : DoorOpenLatencyTest {
        subject :>> locker = systemUnderTest.locker;
    }
    verification offlineRun : OfflineCollectionTest {
        subject :>> hub = systemUnderTest;
    }
}
```

A test team can generate a test plan from this part. A test runner can write the measured values and the verdicts back to the model, or to a report next to it.

## Check the claims

Each satisfaction claim pairs a design element with a requirement. To check a claim:

1. Find the part in the `Satisfaction` package and the requirement that it satisfies.
2. Find the subject of the requirement and the design values that the subject has.
3. Evaluate every assume and require constraint with those values, including the constraints of nested requirements.
4. Record the result. The claim holds only if every constraint holds.

Informal constraints, such as SR-01, have no expression to evaluate. Those requirements need a review or a test case.

Check the claims again after every design change. If someone raises the door actuation time from 0.8 s to 1.9 s, the unlock latency becomes 2.12 s. SWR-02 and SR-04 then both fail.

## Generate other artefacts

The trace chain and the metadata are part of the model, so a tool that reads the model can produce other useful outputs:

- An **interface catalogue**: every port definition, its features, their directions and the `Protocol` metadata of each interface.
- A **component catalogue**: every part definition with `SoftwareComponent` metadata, grouped by owning team.
- A **traceability matrix**: needs, system requirements, software requirements, design elements and test cases in one table.
- **Test stubs**: one test function for each verification definition, named after its short name.

## Common mistakes

- Satisfaction claims that nobody checks. A `satisfy` without a review or a test is only a statement of hope.
- Tests with no objective. Every verification definition must name the requirement that it verifies.
- Software requirements with no link to a system requirement. Add the dependency, or ask why the requirement exists.

## Exercise

Work in [`exercise/S8_Exercise.sysml`](exercise/S8_Exercise.sysml).

1. Derive a software requirement `SWR-04 NotificationPathBudget`: the cloud back end shall deliver a notification within 45 seconds. Its subject is `CloudBackend`. Add a dependency to SR-03.
2. Add a satisfaction claim for a `CloudBackend` part.
3. Add a test case `TC-03 NotificationDelayTest` that verifies SWR-04.
4. Check your satisfaction claim against the design values of `CloudBackend`, as in the steps above.
5. Extension: write the interface catalogue as a Markdown table, with one row for each port definition.

A solution for steps 1 to 3 is in [`solution/S8_Solution.sysml`](solution/S8_Solution.sysml).

## Go deeper

- Part 1 modules [F7](../../part1-fundamentals/F7-requirements/README.md) and [F8](../../part1-fundamentals/F8-analysis/README.md)
