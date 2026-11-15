# F3: Multiplicities, modifiers, packages and names

Real software models are large, so you need precise control over how many of each thing exist, who owns what, and how names are organised. Multiplicities and modifiers make the structure exact. Packages, imports and names keep a large model navigable, in the same way that modules and namespaces keep a large code base navigable. This module also introduces Sysand, the package manager for shared model libraries.

## Learning objectives

After this module, you can:

- Write multiplicities such as `[1]`, `[0..1]`, `[2..8]` and `[*]`.
- Use `abstract`, `ref` and `constant` correctly.
- Explain the difference between composite and referential usages.
- Organise a model into packages and use `private import` and `public import`.
- Use short names, quoted names and aliases, and describe what Sysand does.

## Concepts

### Multiplicities

A multiplicity in square brackets says how many values a usage can have.

| Multiplicity | Meaning | Software example |
|---|---|---|
| `[1]` | Exactly one | One logger per service |
| `[0..1]` | Optional | An optional cache |
| `[2..8]` | Between 2 and 8 | A worker pool with a minimum and maximum size |
| `[*]` or `[0..*]` | Any number | Log entries, open connections |

```sysml
part workers : Worker [2..8];
ref part queue : MessageQueue [0..1];
```

The default multiplicity of a part usage is `[1]`. State the multiplicity explicitly when the default is not what you mean.

### Composite and referential usages

A usage without `ref` is **composite**. The owner contains the part, and the part does not exist without the owner. A usage with `ref` is **referential**. The owner refers to something that exists independently.

```sysml
part def OrderService {
    part workers : Worker [2..8];     // owned: the workers stop when the service stops
    ref part database : Database [1]; // used: the database outlives the service
}
```

| SysML v2 | Software analogue |
|---|---|
| Composite `part` | An object that the owner creates and destroys, such as a thread pool |
| `ref part` | A dependency that the owner receives, such as an injected database client |

This distinction matters in software. A shared database must be a `ref` in each service that uses it, and a composite part of only one owner, such as the platform.

### Modifiers: `abstract` and `constant`

- `abstract` on a definition means that the definition only exists to be specialised. `abstract part def Database` says that every real database is some more specific kind.
- `abstract` on a usage means that the usage is only a collection for its subsets, as in F2.
- `constant` on an attribute means that its value does not change during the life of the owner. A service identifier or a build version is constant. A connection count is not.

```sysml
constant attribute serviceId : String;
```

### Packages and imports

A **package** is a namespace. It groups related elements, in the same way as a Java package or a Python module.

```sysml
package Infrastructure {
    private import DataTypes::*;

    part def Logger {
        attribute level : LogLevel default LogLevel::info;
    }
}
```

- `import DataTypes::*;` imports every visible member of `DataTypes`.
- `import DataTypes::LogLevel;` imports one member only.
- `private import` makes the imported names visible only inside this package.
- `public import` also re-exports the imported names to any package that imports this one.

Without an import, use the qualified name, for example `Infrastructure::Logger`.

A good package structure for software follows the architecture. Put shared data types in one package, reusable infrastructure in another and each application or bounded context in its own package. Then import only what each package needs.

### Names, short names and aliases

Every element can have up to two names:

- A **name**, such as `IdentityService` or `'PostgreSQL Database'`. Put a name in single quotation marks if it contains spaces or other special characters.
- A **short name** in angle brackets, such as `<PG>`. Short names are useful for identifiers, such as requirement numbers or component codes.

An **alias** gives an existing element another name in a namespace:

```sysml
part def <PG> 'PostgreSQL Database' specializes Database;
alias Postgres for 'PostgreSQL Database';
```

`Postgres`, `PG` and `'PostgreSQL Database'` now all refer to the same definition. Aliases are also useful to select a variant. Module S7 uses them for that purpose.

### Sysand: packages across projects

Packages organise names inside one project. **Sysand** shares models between projects. It is a package manager for SysML v2, in the same way that `pip` serves Python and `npm` serves JavaScript.

With Sysand, a team can publish a library of standard definitions, such as company data types or approved infrastructure components. Other projects install that library and import its packages. The project records its dependencies and their versions, so builds are repeatable. See the [Sysand documentation](https://docs.sysand.org/) for the commands.

## Worked example

Open [`models/SWF3_StructureNamespaces.sysml`](models/SWF3_StructureNamespaces.sysml).

1. Find the three packages `DataTypes`, `Infrastructure` and `Application`. Note which package imports which.
2. `DataTypes` uses `public import ScalarValues::*`. As a result, `Infrastructure` can use `Integer` through `DataTypes::*`.
3. In `Infrastructure`, find the short name `<PG>` and the alias `Postgres`.
4. In `OrderService`, find the composite parts and the referential parts. Note the multiplicities.
5. In `ShopBackend`, the service `orders` binds its referential `database` to the composite `mainDb` that the back end owns.

## Common mistakes

- Making a shared resource composite in two owners. A part can have only one composite owner. Use `ref` in the others.
- Forgetting the default multiplicity `[1]`, so that a collection accidentally allows only one element.
- Using `public import` everywhere. Re-exported names leak into every package that imports yours. Prefer `private import`.
- Forgetting the quotation marks around a name with spaces.
- Using `constant` on a value that changes at run time, such as a counter.

## Exercise

Start from [`models/SWF3_Exercise_Challenge.sysml`](models/SWF3_Exercise_Challenge.sysml). It has an identity system in one flat package.

1. Move `AuthMethod` into a package `Common`.
2. Move `Database` and `Cache` into a package `Platform`.
3. Move `IdentityService` and `AuthSystem` into a package `Identity`. Add the imports that each package needs.
4. Give `IdentityService` the short name `<IDS>`, and add the alias `Auth` for it.
5. Make the multiplicities explicit. There are between 1 and 4 token signers, zero or one cache, and exactly one user database. The identity service uses the user database by reference.
6. Make `issuer` a constant attribute.
7. In `AuthSystem`, bind the identity service's user database to `userStore`.

The solution is in [`models/SWF3_Exercise_Solution.sysml`](models/SWF3_Exercise_Solution.sysml).

## Further reading

- Module [S1](../../part2-software-design/S1-method/README.md) organises the case study into one package for each view.
- Module [S7](../../part2-software-design/S7-deployment-and-variants/README.md) uses multiplicities and variants for deployment.
- [Sysand documentation](https://docs.sysand.org/)
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/)
