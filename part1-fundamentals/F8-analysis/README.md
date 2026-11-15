# F8: Expressions, calculations and analysis

A SysML v2 model contains expressions, so the model can calculate its own budgets and check its own constraints. When one value changes, every total and every check that depends on it changes too, in the same way that a spreadsheet recalculates. This module computes a latency and cost budget for a request path and checks it against a limit.

## Learning objectives

After this module, you can:

- Write expressions with arithmetic, comparisons, `sum`, `size` and the conditional `if ? else`.
- Define and invoke a calculation with `calc def`.
- Roll up values over a collection of parts.
- Check a design against a budget with a Boolean attribute.

## Concepts

### Expressions

Attribute values can be expressions over other features. The standard library packages `NumericalFunctions` and `SequenceFunctions` provide functions such as `sum` and `size`.

```sysml
private import NumericalFunctions::*;
private import SequenceFunctions::*;

attribute stageCount : Natural = size(stages);
attribute totalLatency :> ISQ::duration := sum(stages.latency);
attribute withinBudget : Boolean = totalLatency <= latencyBudget;
```

`stages.latency` collects the `latency` of every element of `stages`. This is a **roll-up**, the model equivalent of a `map` and `reduce` over a list.

The conditional expression has the form `if condition ? valueIfTrue else valueIfFalse`:

```sysml
attribute tier : ServiceTier =
    if totalLatency <= 0.1 [s] ? ServiceTier::premium else ServiceTier::regular;
```

### Calculations

A **calculation definition** is a reusable function. It has `in` parameters and a `return` result.

```sysml
calc def AllowedDowntime {
    in attribute availability : Real;
    in attribute periodMinutes : Real;
    return downtimeMinutes : Real = (1 - availability) * periodMinutes;
}

attribute allowedDowntime : Real = AllowedDowntime(0.999, 43200.0);
```

The arguments follow the order of the `in` parameters. A 99.9 % availability over 30 days allows 43.2 minutes of downtime.

| SysML v2 | Software analogue | Where the analogy breaks |
|---|---|---|
| Expression on an attribute | Computed property | It is evaluated by a tool, not at run time |
| `calc def` | Pure function | It has no side effects and cannot change the model |
| Roll-up with `sum(stages.latency)` | `sum(s.latency for s in stages)` | |
| Constraint | Assertion | Tools check it against model values |

### Latency budgets

Performance budgets are a common software analysis. Each stage on the path of a request has a latency. The total must stay within a budget.

```sysml
abstract ref part stages : ProcessingStage [*] = (gateway, auth, checkout, database);

ref part gateway : ProcessingStage subsets stages {
    attribute :>> latency := 0.005 [s];
}
```

The collection `stages` lists the stages explicitly, so `sum(stages.latency)` knows which values to add. Change one stage latency and the total, the budget check and the tier all update.

### Who evaluates the expressions

The expressions are part of the model, so any tool that implements the SysML v2 semantics can evaluate them. In this module, you evaluate them by hand. This shows you exactly what each expression means, and it trains you to predict the result of a change before you make it.

## Worked example

Open [`models/SWF8_Analysis.sysml`](models/SWF8_Analysis.sysml).

1. Find the four stages and the collection `stages`.
2. Calculate the total latency by hand. It is 0.165 s, which is within the 0.2 s budget.
3. Predict the value of `tier`. The total is above 0.1 s, so the tier is `regular`.
4. Change the database latency to 0.15 s and calculate the total again. It is now 0.235 s.
5. Find `withinBudget`. It is now false, because the total is over the 0.2 s budget. Undo the change.

## Common mistakes

- Forgetting to import `NumericalFunctions::*` or `SequenceFunctions::*`, so that `sum` or `size` is unknown.
- Leaving the collection without a value. Without `= (gateway, auth, ...)`, the roll-up does not know which parts to add.
- Adding quantities with different dimensions, such as a duration and a cost. Keep costs as plain numbers or define a separate quantity.
- Calculating values from a model with errors. Fix every error in the Problems panel first.

## Exercise

Start from [`models/SWF8_Exercise_Challenge.sysml`](models/SWF8_Exercise_Challenge.sysml). The request path is over its 0.1 s budget, because data access takes 0.08 s.

1. Define a calculation `ExpectedLatency` with the inputs `hitRatio`, `hitLatency` and `missLatency`. It returns `hitRatio * hitLatency + (1 - hitRatio) * missLatency`.
2. A cache now sits in front of the database. 90 % of reads hit the cache in 0.002 s, and the other reads take 0.08 s. Use `ExpectedLatency` for the latency of `dataAccess`.
3. Add an attribute `headroom`, which is the latency budget minus the total latency.
4. Add an attribute `deployable`, which is true only if the path is within budget and costs at most 2000.0 per month.
5. Calculate `headroom` and `deployable` by hand and check them against the solution.

The solution is in [`models/SWF8_Exercise_Solution.sysml`](models/SWF8_Exercise_Solution.sysml). With the cache, the total latency is about 0.075 s.

## Further reading

- Module [S4](../../part2-software-design/S4-logical-architecture/README.md) rolls up latency, availability and memory across components.
- Module [S8](../../part2-software-design/S8-verification/README.md) checks the satisfaction claims of the case study against its design values.
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/), which defines the expression language and the standard function libraries
