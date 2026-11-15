# F2: Definitions, usages and specialisation

Every SysML v2 model separates **definitions**, which describe a kind of thing, from **usages**, which describe how that kind of thing is used in a particular context. Specialisation, subsetting and redefinition then let you reuse definitions and refine them, much as inheritance and overriding do in object-oriented code. This module teaches these core mechanisms with software examples.

## Learning objectives

After this module, you can:

- Explain the difference between a definition and a usage.
- Choose between `part`, `item` and `attribute` for a given element.
- Use `specializes` (`:>`) to reuse a definition.
- Use `subsets` and `redefines` (`:>>`) to refine usages.
- Use `default`, `=` and `:=` correctly for values.

## Concepts

### Definitions and usages

A **definition** says what a kind of thing is. A **usage** says that a thing of that kind plays a role in some context. The keyword `def` marks a definition. The colon `:` gives the type of a usage.

```sysml
part def Cache {
    attribute maxEntries : Integer default 1000;
}

part def WebServer {
    part cache : Cache;        // a usage of Cache in the context of WebServer
}
```

`Cache` is a definition. `cache` is a usage. Every `WebServer` has a `cache`, and that cache is a `Cache`.

| SysML v2 | Nearest software analogue | Where the analogy breaks |
|---|---|---|
| Definition (`part def`) | Class or type | A definition can be refined in each context without a new class |
| Usage (`part`) | Field or role of an instance | A usage is itself a feature that you can refine, subset and redefine |
| Typing (`:`) | Type annotation | A usage can have more than one type |

### Parts, items and attributes

SysML v2 has several kinds of definition. Three of them cover most structural modelling:

- A **part** is a component of the system that has identity and structure. Examples are a service, a database or a sensor driver.
- An **item** is a thing that flows or is stored, but is not a component of the system. Examples are an HTTP request, a file or a message.
- An **attribute** is a pure value without identity. Examples are a port number, a timeout or a version string.

```sysml
item def HttpRequest {
    attribute path : String;
    attribute body : String;
}
```

A simple test helps. If two copies with the same values are still different things, use a part or an item. If two copies with the same values are the same value, use an attribute.

### Specialisation of definitions

`specializes`, or the shorthand `:>`, makes one definition a subtype of another. The subtype inherits all the features of the supertype.

```sysml
part def InMemoryCache specializes Cache;

part def DistributedCache :> Cache {
    attribute nodes : Integer default 3;
}
```

A `DistributedCache` has `maxEntries` from `Cache` and adds `nodes`. Use `abstract` for a definition that only exists to be specialised, such as `abstract part def Service`.

### Redefinition

`redefines`, or the shorthand `:>>`, replaces an inherited feature with a more specific one. You can change its default value, narrow its type or narrow its multiplicity.

```sysml
part def WebServer specializes Service {
    attribute redefines protocol default Protocol::https;
    attribute :>> listenPort default 443;
}

part def CheckoutService :> Service {
    part :>> cache : DistributedCache;
}
```

Redefinition is close to method overriding. The difference is that you redefine features, not operations, and the new feature must still conform to the original one. `DistributedCache` is a `Cache`, so the redefinition is valid.

### Subsetting

`subsets` says that one usage is a member of a collection that another usage describes.

```sysml
abstract part services : Service [*];
part catalogue : Service subsets services;
part search : Service subsets services;
```

`services` is the collection of all services in the shop. `catalogue` and `search` are named members of that collection. Code that asks for all services then finds both. Subsetting has no direct equivalent in most programming languages. The nearest analogue is a named element that is also registered in a list.

### Values: `default`, `=` and `:=`

SysML v2 gives you three ways to attach a value to a feature:

| Syntax | Meaning | Software analogue |
|---|---|---|
| `attribute port : Integer default 8080;` | A default value that a specialisation or usage can change | Default parameter value |
| `attribute port : Integer = 9000;` | A binding. The feature always equals this value | `final` or `const` field |
| `attribute count : Integer := 0;` | An initial value. The feature starts with this value and can change | Mutable field with an initialiser |

```sysml
part checkout : CheckoutService {
    attribute :>> listenPort = 9000;
}
attribute openConnections : Integer := 0;
```

## Worked example

Open [`models/SWF2_DefinitionsUsages.sysml`](models/SWF2_DefinitionsUsages.sysml). It models an online shop with several services.

1. Find the abstract definition `Service` and its three features.
2. Follow the specialisations `WebServer :> Service` and `CheckoutService :> Service`. Note what each one redefines.
3. In `OnlineShop`, find the usage `checkout`. It binds `listenPort` to `9000` for this shop only. The definition `CheckoutService` is unchanged.
4. Find the collection `services` and the two parts that subset it.
5. In the editor, use "Go to definition" on `cache` in `CheckoutService`. The editor takes you to the inherited feature in `Service`.

## Common mistakes

- Using `part` for a message or a file. Use `item` for things that flow.
- Using `attribute` for something with identity, such as a user account. Use a part or an item.
- Declaring a new feature with the same name as an inherited one instead of redefining it. Use `redefines` or `:>>`.
- Using `=` when you mean a default. A binding cannot be changed later. Use `default` if a specialisation must be able to change the value.
- Mixing up `specializes` (between definitions) with `subsets` (between usages). The shorthand `:>` works for both, so read the context.

## Exercise

Start from [`models/SWF2_Exercise_Challenge.sysml`](models/SWF2_Exercise_Challenge.sysml). It defines a `JobScheduler` with workers and a job queue.

1. Define `GpuWorker` as a specialisation of `Worker`. Redefine `threads` with the default 8.
2. Define `CronScheduler` as a specialisation of `JobScheduler`. Redefine `pollIntervalSeconds` with the default 1.
3. In `ReportingPlatform`, add a part `scheduler` of type `CronScheduler`. Bind `maxWorkers` to the fixed value 2 in this context.
4. Inside `scheduler`, add two workers, `primary` and `backup`, that subset `workers`. Make `primary` a `GpuWorker`.

The solution is in [`models/SWF2_Exercise_Solution.sysml`](models/SWF2_Exercise_Solution.sysml).

## Further reading

- Module [S4](../../part2-software-design/S4-logical-architecture/README.md) uses definitions, usages and specialisation to model software components.
- Module [S7](../../part2-software-design/S7-deployment-and-variants/README.md) uses redefinition to select deployment variants.
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/)
- [SysML v2 cheat sheet](https://sensmetry.com/sysml-cheatsheet/)
