# Contributing

Thank you for helping to improve this course.

## Exercise work

Do your exercises in your own fork of the repository, as module [F0](part1-fundamentals/F0-setup/README.md) explains. Do not open pull requests with exercise or capstone work against this repository. We close them without review.

## Report a mistake

Open an issue for:

- an error in a model, such as a problem that Syside Editor reports
- text that is wrong, unclear or out of date
- a broken link.

Give the module (for example `S7`), the file and the line. For a model error, copy the message from the **Problems** panel into the issue.

## Suggest a change

For a small fix, such as a typo, a broken link or a one-line model correction, open a pull request directly.

For a larger change, such as a new exercise or a change to the case study, open an issue first. The ParcelHub models depend on each other, so a change in one view can break the exercises of later modules.

## Check your change

Before you open a pull request:

1. Open the repository folder in VS Code with Syside Editor. Make sure that the **Problems** panel shows no errors or warnings.
2. Run `npx sysml-validate@0.59.0 part1-fundamentals part2-software-design`, as CI does. Two warnings in module F3 are known. There must be no errors.
3. Keep every top-level package name unique. The naming conventions are in the [README](README.md#conventions).
4. Write in British English, and keep SysML keywords such as `specializes` in their standard spelling.

## Licence

By contributing, you agree that your contribution is available under the [MIT licence](LICENSE) of this repository.
