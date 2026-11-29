# F0: Set up the tools and check your first model

This module installs the tools that the programme uses and checks that they work. At the end, you have an editor that checks SysML v2 as you type and a Git branch for your exercises. Complete it before module F1. It takes about 30 minutes.

## Learning objectives

After this module, you can:

- Open and edit a SysML v2 model in VS Code with Syside Editor.
- Read an error message from the editor and find its cause.
- Keep your exercise work on a Git branch in your own fork and open a pull request for it.

## What you need

| Tool | Purpose | Notes |
|---|---|---|
| Git | Version control of the course and your exercises | Any recent version |
| GitHub account | Holds your fork of the course | A free account is enough |
| VS Code | The editor | Any recent version |
| Syside Editor | SysML v2 language support in the editor | A free VS Code extension |

## Step 1: Get the course

1. Open [the course repository](https://github.com/TokyoDanInJapan/sysml-software) on GitHub and select **Fork**. GitHub creates a copy of the course under your account.
2. Clone your fork and create a branch for your work:

   ```bash
   git clone https://github.com/<your-github-name>/sysml-software.git
   cd sysml-software
   git switch -c exercises/<your-name>
   ```

Keep all your exercise changes on this branch. The `main` branch then stays a clean copy of the course, and you can compare your work with it at any time.

Your fork belongs to you, so you can push to it and open pull requests in it. Do not open pull requests for exercise work against the course repository. To report a mistake in the course, see [`CONTRIBUTING.md`](../../CONTRIBUTING.md).

## Step 2: Install the editor support

1. Install VS Code.
2. Install the **Syside Editor: SysML v2 Essential** extension (`sensmetry.syside-editor`) from the VS Code extension marketplace.
3. Open the `sysml-software` folder in VS Code.

The extension checks every `.sysml` file in the folder as you type. It underlines each problem in the file and lists all problems in the **Problems** panel (**View > Problems**).

## Step 3: Check your first model

Open [`models/SWF0_FirstModel.sysml`](models/SWF0_FirstModel.sysml) in VS Code.

```sysml
package SWF0_FirstModel {
    doc /* A first model to check that the tools work. */

    private import ScalarValues::*;

    part def Greeter {
        doc /* A service that returns a greeting. */
        attribute greeting : String default "Hello, SysML v2";
        attribute replicas : Integer default 1;
    }

    part greeter : Greeter;
}
```

The editor underlines nothing, and the Problems panel lists no problems for this file. Module F1 explains what each line of the model means.

## Step 4: Read an error

Make these changes one at a time. After each change, read the message in the editor and in the Problems panel. Undo the change before you make the next one.

1. Delete the semicolon after `part greeter : Greeter`.
2. Change `: Greeter` to `: Greter`.
3. Delete the line `private import ScalarValues::*;`.

| Change | What the editor reports |
|---|---|
| Missing semicolon | A syntax error at the end of the declaration |
| Misspelt type | `Greter` cannot be resolved |
| Missing import | `String` and `Integer` cannot be resolved |

The first error is a syntax error. The model is not valid text. The other two are name resolution errors. The text is valid, but a name refers to nothing. Most errors in this programme are one of these two kinds.

## Step 5: Commit and open a pull request

Make one small change that keeps the model valid, for example `replicas` from 1 to 2. Then commit it and push it to your fork:

```bash
git add part1-fundamentals/F0-setup/models/SWF0_FirstModel.sysml
git commit -m "F0: change the number of replicas"
git push -u origin exercises/<your-name>
```

On GitHub, open a pull request in your fork from your branch to the `main` branch of your fork. Ask another participant to review the diff. Before you ask for a review, make sure that the Problems panel shows no errors.

GitHub turns off Actions in a new fork. Open the **Actions** tab of your fork once and enable workflows. The course workflow then checks every model on each push, with `sysml-validate`.

## Common mistakes

- Opening one file instead of the repository folder. The editor then cannot resolve names that other files define.
- Ignoring warnings. A warning often points to a real modelling mistake.
- Working on `main`. Create your branch first.
- Opening the pull request against the course repository. GitHub suggests it by default, so change the base repository to your fork.

## Exercise

1. Add an attribute `language : String` to `Greeter`. The editor reports an error, because `language` is a SysML keyword. Rename the attribute to `greetingLanguage` and make sure that the error disappears.
2. Add a second part, `backupGreeter : Greeter`. Make sure that the editor shows no errors.
3. Commit both changes on your branch and look at the result of `git diff main`.

## Further reading

- [Syside Editor](https://sensmetry.com/syside/)
- [SysML v2 cheat sheet](https://sensmetry.com/sysml-cheatsheet/)
