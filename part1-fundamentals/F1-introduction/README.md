# F1: SysML v2 and model-based software engineering

SysML v2 is a formal modelling language for systems, and its textual notation lets software teams treat a design model like source code. You write the model in plain text files, keep it in Git, review it in pull requests and check it in a CI pipeline. This module explains what SysML v2 is, how it relates to KerML, which tools you use in this programme, and how to read a first textual model.

## Learning objectives

After this module, you can:

- Explain what SysML v2 is and how it differs from SysML v1 and UML.
- Describe the relationship between KerML and SysML v2.
- Explain why a textual modelling language suits software teams.
- Name the tools in this programme and what each one does.
- Read a small textual model and describe the system that it defines.

## Concepts

### What SysML v2 is

SysML v2 is the second major version of the Systems Modeling Language, published by the Object Management Group (OMG). It describes the structure, behaviour, requirements and analysis of a system in one consistent model.

SysML v2 is a new language, not an extension of UML. SysML v1 was a UML profile, so its meaning depended on UML and on tool-specific diagrams. SysML v2 has its own formal semantics and a standard textual notation. It also has a standard API, so tools can exchange models.

### KerML and SysML v2

SysML v2 is built on the **Kernel Modeling Language (KerML)**. KerML defines the basic concepts that every model uses:

- **Types** and **classifiers**, which describe kinds of things.
- **Features**, which describe the properties and parts of a type.
- **Specialisation**, which lets one type reuse and refine another.

SysML v2 adds systems-engineering concepts on top of KerML, such as parts, ports, actions, states and requirements. Most of the time you write SysML. The KerML layer explains why the language behaves consistently.

### Textual and graphical notation

SysML v2 has two standard notations for the same model:

- The **textual notation** is a language with a precise grammar, similar to a programming language.
- The **graphical notation** shows views of the model as diagrams.

Both notations show the same underlying model. A diagram is a view of part of the model, and the text is the full definition. This programme uses the textual notation, because the text is the source of truth that you edit, review and version.

### Why the textual notation suits software teams

Software teams already have a mature workflow for text. A textual model fits into that workflow without new infrastructure.

| Software practice | What it gives a SysML v2 model |
|---|---|
| Git version control | Full history of every design decision, with branches for alternatives |
| Pull request review | Line-by-line comments on a design change |
| `git diff` | A readable record of exactly what changed in the design |
| CI pipelines | Automatic checks that the model is valid on every push |
| Scripts and code generation | Reports, documents and stubs generated from the model |

The analogy with code is strong, but it has a limit. A SysML v2 model describes a system, and it does not run like a program. Tools can evaluate expressions and simulate behaviour, but the model is a specification, not an implementation.

### Tools in this programme

- **Syside Editor** is a free VS Code extension. It checks syntax and semantics as you type and shows errors and warnings. Module [F0](../F0-setup/README.md) explains how to install it.
- **Sysand** is a package manager for SysML v2. It installs shared model libraries into your project, in the same way that `pip` or `npm` install code libraries. You meet it in module F3.
- **Git** stores the model and its history.

### Reading a textual model

A textual model is a set of nested declarations. Each declaration starts with a keyword that tells you what kind of element it is.

```sysml
package SWF1_HelloSystem {
    private import ScalarValues::*;

    part def WebApplication {
        part frontEnd : FrontEnd;
        part backEnd : BackEnd;
        part database : Database;
    }

    part def BackEnd {
        attribute implementationLanguage : String default "Python";
        attribute instances : Integer default 2;
    }
}
```

Read this model as follows:

1. `package` groups related elements and gives them a namespace.
2. `private import ScalarValues::*;` makes the standard types `String`, `Integer`, `Real` and `Boolean` available.
3. `part def WebApplication` defines a kind of system.
4. `part backEnd : BackEnd;` says that every `WebApplication` has a part called `backEnd`, of the kind `BackEnd`.
5. `attribute instances : Integer default 2;` gives `BackEnd` a value property with a default value.

Curly braces `{ }` hold the contents of an element. A semicolon ends a declaration that has no body. Comments that start with `//` are notes for the reader and are not part of the model. The `doc` keyword adds documentation that is part of the model.

### Version control of models

Keep each model in Git, as you keep code. A change to the design then appears as a normal diff:

```diff
     part def BackEnd {
         attribute implementationLanguage : String default "Python";
-        attribute instances : Integer default 2;
+        attribute instances : Integer default 4;
     }
```

A reviewer can see that the number of back-end instances changed from 2 to 4. They can ask why in the pull request, and the answer stays in the history.

## Worked example

Open [`models/SWF1_HelloSystem.sysml`](models/SWF1_HelloSystem.sysml) in VS Code.

1. Find the four definitions: `WebApplication`, `FrontEnd`, `BackEnd` and `Database`.
2. Hover over `BackEnd` in the line `part backEnd : BackEnd;`. The editor shows the definition.
3. Change `default "Python"` to `default Python` (without quotation marks). The editor reports an error, because `Python` is not a known name. Undo the change.
4. Commit the file to Git and change the default number of instances. Run `git diff` and read the result.

## Common mistakes

- Forgetting the semicolon at the end of a declaration without a body.
- Forgetting to import `ScalarValues::*`, so that `String` and `Integer` are unknown names.
- Writing comments with `//` when the text must be part of the model. Use `doc` for documentation that tools can read.
- Treating a diagram as the model. The diagram is only a view.

## Exercise

Start from [`models/SWF1_Exercise_Challenge.sysml`](models/SWF1_Exercise_Challenge.sysml).

1. Add a `Cache` definition with an attribute `maxEntries` of type `Integer` and a default of 10000.
2. Add a `JobRunner` definition with an attribute `schedule` of type `String` and the default `"0 2 * * *"`.
3. Add a `cache` part and a `jobRunner` part to `WebApplication`.
4. Add a `doc` comment to each new definition.
5. Make sure that the editor shows no errors. Commit your change and look at the diff.

The solution is in [`models/SWF1_Exercise_Solution.sysml`](models/SWF1_Exercise_Solution.sysml).

## Further reading

- Module [F0](../F0-setup/README.md) sets up the tools. Module [F2](../F2-definitions-and-usages/README.md) continues with definitions and usages.
- Module [S1](../../part2-software-design/S1-method/README.md) shows how the ideas in this module become a modelling method for software teams.
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/)
- [SysML v2 release repository](https://github.com/Systems-Modeling/SysML-v2-Release), with example models and the standard library source
- [Syside Editor](https://sensmetry.com/syside/)
