# S9: Capstone project

In the capstone project, you add one new feature to ParcelHub and carry it through every view, from the stakeholder need to a test case. The project tests whether you can apply the whole method on your own. Work alone or in pairs. Plan for one day.

## The feature: temperature-controlled compartments

A grocery chain wants to deliver chilled food to ParcelHub lockers. Some lockers will have refrigerated compartments. The food must stay between 2 °C and 8 °C until the recipient collects it. If the temperature leaves that range for more than 15 minutes, the parcel is unsafe. The grocery chain must then be told, and the recipient must not be able to collect the parcel.

## Deliverables

Create a folder `capstone/<your-name>/` with these files. Each file holds one top-level package whose name starts with `ParcelHubCapstone`.

| Step | View | What to deliver | Modules |
|---|---|---|---|
| 1 | Context | A new actor for the grocery chain. A new use case for chilled delivery. Any new external interface on a specialisation of the black box. | S2 |
| 2 | Requirements | At least one stakeholder need and three system requirements. At least two of them must be formal, with quantities. Derivation links to the needs. | S3 |
| 3 | Logical architecture | A temperature monitoring component in the locker firmware, and any cloud changes. Metadata on each new component. Computed properties for the new requirements. | S4 |
| 4 | Interfaces and data | New messages and ports, for example for temperature readings and alerts. An interface definition with flows and protocol metadata. | S5 |
| 5 | Behaviour | A state machine for a refrigerated compartment, with a time event for the 15-minute rule. A change to a workflow, if collection or deposit changes. | S6 |
| 6 | Deployment | The temperature sensor and cooling unit as platform parts. A variant for lockers with and without refrigeration. One configuration that uses it. | S7 |
| 7 | Verification | At least one software requirement. Satisfaction claims. At least one test case. | S8 |
| 8 | Review | A short `README.md` that explains your design decisions and lists open questions. | All |

Specialise or import the existing ParcelHub packages. Do not edit the case study files, so that every participant starts from the same base.

## Hints

- Start from the need and the system requirements. They decide what the rest of the model must show.
- "Between 2 °C and 8 °C" is two constraints. Write a template for a range if you want to reuse it.
- The 15-minute rule is a time event in a state such as `outOfRange`: `accept after 15 [SI::minute]`.
- Ask where the decision "this parcel is unsafe" is made. If the locker makes it, it works offline. If the cloud makes it, the locker must report every reading. Record your choice and the reason in the review file.
- A variation is a closed set, so you cannot add a refrigerated variant to an existing variation. Follow the `NetworkConnection` pattern from module S7, with an abstract definition that a new variation specialises.
- Use `ISQ::thermodynamicTemperature` with `SI::K`, or a `Real` in degrees Celsius with a `doc` comment. Check what your tools can evaluate.

## Check your work

Before you hand in the project:

1. Open the repository folder in VS Code and fix every error and warning in `capstone/<your-name>`.
2. Check each satisfaction claim against your design values, as in module S8. Every formal requirement must pass, or your review file must explain why it fails.
3. Open a pull request in your fork, as in module [F0](../../part1-fundamentals/F0-setup/README.md). Ask another participant to review it, using the checklist below.

A reference design is in [`solution/`](solution/README.md). Read it after you hand in your own.

## Review checklist

- Can you trace each system requirement to a need, and each need to at least one system requirement?
- Does every formal requirement constrain a black-box attribute, with a unit?
- Does every new component have ports, and does every port have a contract?
- Do the flows go from `out` features to `in` features?
- Does the state machine say what happens for every event in every state, or does the `doc` comment explain why an event is ignored?
- Is every new component allocated to a platform?
- Does every configuration select one variant for every variation?
- Does every software requirement have a satisfaction claim and a test case?

## Assessment rubric

Score each criterion from 0 to 3. The maximum score is 24.

| Criterion | 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| Model validity | Does not load | Errors | Warnings only | No errors or warnings |
| Requirements | Missing | Informal only | Formal, but some are not measurable | Formal, measurable, traced to needs |
| Architecture | Missing | Components with no ports | Ports and interfaces, some gaps | Complete, with delegation and computed properties |
| Interfaces and data | Missing | Messages only | Ports and flows, inconsistent directions | Consistent contracts with protocol metadata |
| Behaviour | Missing | Workflow or states, not linked | Linked to components, some events unhandled | Complete state machine with time events, linked to components |
| Deployment and variants | Missing | Platforms only | Allocation, no variants | Allocation, variants and a configuration |
| Verification | Missing | Claims only | Claims and tests, not checked | Claims and tests, checked against the design values |
| Design rationale | Missing | Lists decisions | Explains decisions | Explains decisions, alternatives and open questions |

A score of 16 or more is a pass. A score of 21 or more shows that the participant can lead a modelling effort on a real project.

## After the programme

Apply the method to your own system:

1. Model the context and the system requirements first. Review them with the people who own the requirements.
2. Add the logical architecture and the interfaces for the part of the system that changes most often.
3. Put the model in the same repository as the code, and review model changes in pull requests.
4. Add calculations and constraints for the quality attributes that cause the most problems in production.
