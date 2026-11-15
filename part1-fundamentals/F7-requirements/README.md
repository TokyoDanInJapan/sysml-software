# F7: Requirements, constraints, satisfaction and verification

In SysML v2, a requirement is a model element with a subject, an identifier and, where possible, a constraint that a tool can evaluate. This makes requirements testable in the model itself. You decompose user requirements into system requirements, reuse common patterns with templates, link design elements with `satisfy` and link test cases with `verify`. This module models the requirements of a login service.

## Learning objectives

After this module, you can:

- Define a requirement with a subject, a short-name identifier and documentation.
- Decompose a requirement into child requirements.
- Write formal requirements with `assume constraint` and `require constraint`.
- Define and reuse requirement templates.
- Link a design to requirements with `satisfy requirement`, and define a verification case with `verify`.

## Concepts

### Requirement definitions

A **requirement definition** states what a subject must do or be. The **subject** is the thing that the requirement constrains.

```sysml
requirement def <'UR-1'> SecureAccess {
    subject service : Specification::LoginService;
    doc
    /* Users shall be able to log in quickly and securely. */
}
```

- The short name `<'UR-1'>` is the requirement identifier. Use the identifier scheme that your project already uses.
- The subject is typed by a black-box specification, `Specification::LoginService`. User requirements must not depend on design decisions.

| SysML v2 | Software analogue | Where the analogy breaks |
|---|---|---|
| `requirement def` | User story, ticket, acceptance criterion | It has a typed subject and can contain evaluable constraints |
| `require constraint` | Assertion, acceptance test condition | Tools evaluate it against the model, not against running code |
| `satisfy` | "Implements" link in a tracker | The link is part of the model, so scripts can check it |
| `verification def` | Test case | It states which requirement it verifies and returns a verdict |

### Decomposition

A requirement can contain child requirements. By default, the subject of each child is bound to the subject of the parent.

```sysml
requirement def <'SR-1'> SecureLogin specializes UserRequirements::SecureAccess {
    subject redefines service : LoginService;

    requirement : ResponseTime;
    requirement : LockOut;
    requirement : PasswordLength;
}
```

`SR-1` specialises `UR-1` and redefines the subject with the design component. This keeps the trace from the user requirement to the system requirements.

### Formal requirements with constraints

A **constraint** is a Boolean expression. A requirement can have two kinds:

- `require constraint` states what the subject must achieve.
- `assume constraint` states the conditions under which the requirement applies.

```sysml
requirement def <'SR-1.2'> LockOut {
    subject service : LoginService;
    assume constraint { service.usesPasswords }
    require constraint { service.maxFailedAttempts <= 5 }
}
```

If the assumption is false, the requirement does not apply. A tool reports this differently from a failed requirement.

### Requirement templates

Many requirements have the same shape, such as an upper limit or a minimum ratio. A **template** is a requirement definition with parameters.

```sysml
requirement def UpperLimit {
    doc
    /* The value of {actual} shall not be greater than {limit}. */
    attribute actual;
    attribute limit;
    require constraint { actual <= limit }
}

requirement def <'SR-1.1'> ResponseTime specializes Templates::UpperLimit {
    subject service : LoginService;
    attribute :>> actual = service.responseTime;
    attribute :>> limit = 0.5 [s];
}
```

`ResponseTime` inherits the constraint from the template. The placeholders in the documentation, such as `{actual}`, help scripts generate readable text.

### Satisfaction

`satisfy requirement` says that a design element meets a requirement. Put it in the design element.

```sysml
part def LoginService specializes Specification::LoginService {
    attribute responseTime :> ISQ::duration = 0.4 [s];
    satisfy requirement : SystemRequirements::SecureLogin;
}
```

A satisfaction is a claim. Module F8 shows how a script evaluates the constraints to check the claim.

### Verification cases

A **verification definition** describes a test. Its **objective** says which requirement it verifies. It returns a verdict of type `VerdictKind` from the standard library package `VerificationCases`.

```sysml
verification def <'VC-1'> ResponseTimeTest {
    subject service : LoginService;
    objective {
        verify requirement : SystemRequirements::ResponseTime;
    }
    return verdict : VerdictKind = PassIf(service.responseTime <= 0.5 [s]);
}
```

`PassIf` returns `pass` if its argument is true and `fail` otherwise. In a real project, the verification case describes the test procedure. The test result then comes from a test run, not only from the model value.

## Worked example

Open [`models/SWF7_Requirements.sysml`](models/SWF7_Requirements.sysml).

1. Find the user requirement `UR-1`. Its subject is the black-box `Specification::LoginService`.
2. Find `SR-1` and its three children. Note how `SR-1` redefines the subject.
3. Find the template `UpperLimit` and the requirement `SR-1.1` that uses it.
4. Find the assumption in `SR-1.2`.
5. In `Design::LoginService`, find the `satisfy` relationship. Check by hand that each constraint is true for the design values.
6. Find the verification case `VC-1` and its objective.

## Common mistakes

- Typing the subject of a user requirement with a design component. Use a black-box specification.
- Writing every requirement as text only. Add a constraint whenever the requirement is measurable.
- Writing a quantity limit without a unit, such as `limit = 0.5`. Write `0.5 [s]`.
- Putting `satisfy` in the requirement. The design element satisfies the requirement, so the relationship belongs in the design.
- Confusing satisfaction and verification. `satisfy` claims that the design meets the requirement. `verify` names the test that proves it.

## Exercise

Start from [`models/SWF7_Exercise_Challenge.sysml`](models/SWF7_Exercise_Challenge.sysml). It describes an API gateway that protects back-end services.

1. Define the user requirement `<'UR-2'> ProtectBackEnd` with the subject `Specification::ApiGateway`.
2. Define `<'SR-2'> OverloadProtection`. It specialises `UR-2`, redefines the subject and contains `SR-2.1` and `SR-2.2`.
3. Use the `UpperLimit` template to define `<'SR-2.1'> RateLimit` (at most 200 requests per second per client) and `<'SR-2.2'> UpstreamTimeout` (at most 60 s).
4. Make `Design::ApiGateway` satisfy `SR-2`.
5. Define the verification case `<'VC-2'> RateLimitTest` that verifies `SR-2.1`.

The solution is in [`models/SWF7_Exercise_Solution.sysml`](models/SWF7_Exercise_Solution.sysml).

## Further reading

- Module [S3](../../part2-software-design/S3-requirements/README.md) writes measurable software requirements with templates.
- Module [S8](../../part2-software-design/S8-verification/README.md) traces requirements to design elements and test cases, and checks the claims against the design values.
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/)
