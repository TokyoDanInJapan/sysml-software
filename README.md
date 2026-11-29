# Designing Software-Based Systems with SysML v2

This training programme teaches software engineers, architects and systems engineers how to use SysML v2 to design software-based systems. Part 1 teaches the language from first principles. Part 2 applies it to one realistic software system, from the first stakeholder need to verification.

The programme is self-contained. It needs no earlier SysML course.

## Who this programme is for

- Software engineers and architects who want a precise, analysable model of their system instead of drawings that drift from the code.
- Systems engineers who work on products where software delivers most of the function.
- Technical leads who must trace requirements to components, interfaces and tests.

Participants need basic programming experience and familiarity with Git. No previous SysML or UML knowledge is necessary.

## Learning outcomes

After the programme, a participant can:

1. Read and write SysML v2 textual notation with confidence.
2. Explain the difference between definitions and usages, and use specialisation, subsetting and redefinition correctly.
3. Model the context, use cases and requirements of a software system, including measurable quality attributes.
4. Model a logical software architecture as components, ports, interfaces and message flows.
5. Model software behaviour as workflows (actions) and lifecycles (state machines).
6. Allocate software components to execution platforms and model deployment variants.
7. Link the design to requirements with `satisfy` and `verify`, and check the satisfaction claims against the design values.

## Structure

The programme has two parts and a capstone project. Each module has a `README.md` with learning objectives, explanations, worked examples, an exercise and a solution.

### Part 1: SysML v2 fundamentals

| Module | Topic |
|---|---|
| [F0](part1-fundamentals/F0-setup/README.md) | Set up the tools and check your first model |
| [F1](part1-fundamentals/F1-introduction/README.md) | SysML v2 and model-based software engineering |
| [F2](part1-fundamentals/F2-definitions-and-usages/README.md) | Definitions, usages and specialisation |
| [F3](part1-fundamentals/F3-structure-and-namespaces/README.md) | Multiplicities, modifiers, packages and names |
| [F4](part1-fundamentals/F4-attributes-and-annotations/README.md) | Attributes, quantities, enumerations and annotations |
| [F5](part1-fundamentals/F5-connections-and-interfaces/README.md) | Connections, ports, interfaces, items and flows |
| [F6](part1-fundamentals/F6-behaviour/README.md) | Actions, successions and state machines |
| [F7](part1-fundamentals/F7-requirements/README.md) | Requirements, constraints, satisfaction and verification |
| [F8](part1-fundamentals/F8-analysis/README.md) | Expressions, calculations and analysis |

### Part 2: Applying SysML v2 to software-based systems

Part 2 uses one running case study, **ParcelHub**. ParcelHub is a network of smart parcel lockers. It has firmware in each locker, a set of cloud services, an operator portal, and APIs for courier companies and recipient apps. The case study model is in [`part2-software-design/parcelhub`](part2-software-design/parcelhub/README.md).

| Module | Topic | Case study model |
|---|---|---|
| [S1](part2-software-design/S1-method/README.md) | A modelling method for software systems | `PH00_Foundation.sysml` |
| [S2](part2-software-design/S2-context-and-use-cases/README.md) | System context, stakeholders and use cases | `PH01_Context.sysml` |
| [S3](part2-software-design/S3-requirements/README.md) | Software requirements and quality attributes | `PH02_Requirements.sysml` |
| [S4](part2-software-design/S4-logical-architecture/README.md) | Logical architecture: components and layers | `PH03_LogicalArchitecture.sysml` |
| [S5](part2-software-design/S5-interfaces-and-data/README.md) | Interfaces, APIs and data | `PH04_Interfaces.sysml` |
| [S6](part2-software-design/S6-behaviour/README.md) | Software behaviour: workflows and lifecycles | `PH05_Behaviour.sysml` |
| [S7](part2-software-design/S7-deployment-and-variants/README.md) | Deployment, allocation and variants | `PH06_Deployment.sysml` |
| [S8](part2-software-design/S8-verification/README.md) | Traceability and verification | `PH07_Verification.sysml` |
| [S9](part2-software-design/S9-capstone/README.md) | Capstone project | Your own extension |

## Suggested schedule

The programme suits five days of instructor-led training, or ten half-day sessions spread over several weeks.

| Day | Morning | Afternoon |
|---|---|---|
| 1 | F0, F1 | F2, F3 |
| 2 | F4, F5 | F6 |
| 3 | F7, F8 | S1, S2 |
| 4 | S3, S4 | S5, S6 |
| 5 | S7, S8 | S9 capstone and review |

Most modules take about 90 minutes: 30 minutes of explanation, 15 minutes of worked example and 45 minutes of exercise and discussion. F0 takes about 30 minutes. Ask participants to complete F0 before the first day if they can, so that the course starts with working tools.

## Tools

- **Syside Editor**, a free VS Code extension that checks models as you type ([website](https://sensmetry.com/syside/)).
- **Sysand** for installing shared model libraries ([documentation](https://docs.sysand.org/)).
- **[sysml-validate](https://www.npmjs.com/package/sysml-validate)**, a free command-line checker from the [SysML v2 extension](https://marketplace.visualstudio.com/items?itemName=voidaliot.vscode-sysml-v2) by voidaliot. CI runs it on every push. It is optional on your own machine.
- **Git** for version control of models.

Module [F0](part1-fundamentals/F0-setup/README.md) explains how to install them. To check every model in the programme, open the repository folder in VS Code. The **Problems** panel lists every error and warning. To check them from the command line, with Node.js 20 or later:

```bash
npx sysml-validate@0.59.0 part1-fundamentals part2-software-design
```

The two checkers are independent, so one can report what the other accepts. Neither evaluates the satisfaction claims. Module [S8](part2-software-design/S8-verification/README.md) explains how to check those.

## References

- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/): the language standard, including the standard model libraries.
- [SysML v2 release repository](https://github.com/Systems-Modeling/SysML-v2-Release): the pilot implementation, example models and the standard library source.
- [SysML v2 cheat sheet](https://sensmetry.com/sysml-cheatsheet/): a one-page summary of the textual notation.

## Conventions

- Each model file holds one top-level package. The editor resolves all top-level packages in one global scope, so every package name in the repository must be unique. Package names in Part 1 start with `SWF`, the case study packages start with `ParcelHub`, and capstone packages start with `ParcelHubCapstone`.
- Requirement identifiers use short names, for example `<'SR-04'>`.
- Prose uses British English. SysML keywords such as `specializes` keep their standard spelling.

## Assessment

Assess each participant on the capstone project (module S9). The rubric is in the capstone module. Short exercises in each module give formative feedback and are not graded.

## Contributing

To work through the exercises, fork the repository, as module [F0](part1-fundamentals/F0-setup/README.md) explains. To report a mistake or suggest an improvement, see [`CONTRIBUTING.md`](CONTRIBUTING.md).

## Licence

The course text and models are available under the [MIT licence](LICENSE).
