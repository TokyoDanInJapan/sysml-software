# F4: Attributes, quantities, enumerations and annotations

Attributes give a model its data. In software terms, attribute definitions are value types, such as a money amount, an address or a retry policy, and enumerations are closed sets of values, such as a payment status. Quantities with units make timing and performance values exact, so `2 [s]` cannot be confused with 2 milliseconds. Annotations then add documentation, comments, embedded code and your own metadata to any element.

## Learning objectives

After this module, you can:

- Define attribute definitions as value types and create values with `new`.
- Use quantities and units from the ISQ and SI libraries.
- Define and use enumerations.
- Annotate elements with `doc`, `comment`, `locale` and textual representations.
- Define your own metadata with `metadata def` and apply it with `@`.

## Concepts

### Attribute definitions as value types

An **attribute definition** describes a value without identity. Two `Money` values with the same amount and currency are the same value.

```sysml
attribute def Money {
    attribute amount : Real;
    attribute currency : Currency;
}

attribute dailyLimit : Money default new Money(10000.0, Currency::EUR);
```

`new Money(...)` creates a value. The arguments follow the order of the attributes in the definition.

| SysML v2 | Software analogue | Where the analogy breaks |
|---|---|---|
| `attribute def` | Value object, record, data transfer object (DTO) | It has no methods. Behaviour goes in actions and calculations |
| `enum def` | Enumeration | Literals cannot carry extra fields |
| `attribute` usage | Field of a value type | It can be redefined and subset like any feature |

### Quantities and units

The standard libraries **ISQ** (International System of Quantities) and **SI** (International System of Units) provide physical quantities and their units. Import them as follows:

```sysml
private import ISQ::*;
private import SI::*;
```

Declare a quantity by subsetting a library quantity with `:>`. Write a value as a number followed by a unit in square brackets:

```sysml
attribute timeout :> ISQ::duration default 2 [s];
attribute sessionTimeout :> ISQ::duration default 15 [SI::minute];
attribute supplyPower :> ISQ::power default 4 [W];
```

Software models use durations most of all: timeouts, latencies, polling periods and token lifetimes. Embedded software also needs physical quantities, such as power, temperature and length. Tools can check that units are consistent, so a timeout in seconds cannot be added to a length in metres.

### Enumerations

An **enumeration** defines a fixed set of literal values.

```sysml
enum def PaymentStatus {
    enum pending;
    enum authorised;
    enum declined;
}

attribute status : PaymentStatus := PaymentStatus::pending;
```

Refer to a literal with its qualified name, such as `PaymentStatus::pending`.

### Documentation and comments

`doc` adds documentation that belongs to the element that contains it. `comment` adds a note. A comment can have a name and can say which element it is `about`.

```sysml
part def PaymentGateway {
    doc locale "en_GB"
    /* Sends card payments to the external payment provider. */

    doc docDe locale "de_DE"
    /* Sendet Kartenzahlungen an den externen Zahlungsanbieter. */

    comment timeoutNote about timeout
    /* Keep the timeout short, so that a slow provider does not block checkout. */

    attribute timeout :> ISQ::duration default 2 [s];
}
```

- `locale` gives the language of the text. Scripts can then generate documentation in more than one language.
- A name, such as `docDe` or `timeoutNote`, lets scripts find the element.
- Text in `/* ... */` is part of the model. Text after `//` is not.

### Textual representations

A **textual representation** embeds text in another language, for example a code fragment, a pseudo-code algorithm or a query. Use `language` inside an element, or `rep` with a name.

```sysml
action authorise {
    language "python"
    /* response = provider.authorise(card, amount, timeout=2.0) */
}
```

Tools do not run this code. It records intent, and scripts can extract it for documentation or code generation.

### User-defined metadata

A **metadata definition** lets you add your own structured information to elements, similar to an annotation in Java or a decorator in Python. This is how you add software-specific concepts, such as "owning team" or "implementation language", without changing the language.

```sysml
metadata def SoftwareComponent {
    attribute owningTeam : String;
    attribute implementationLanguage : String;
}

part def PaymentGateway {
    @SoftwareComponent {
        owningTeam = "Payments";
        implementationLanguage = "Kotlin";
    }
}
```

The `@` symbol applies the metadata to the element that contains it. Scripts can then list every component with its owning team, or check that every component has an owner. Part 2 uses this technique for stereotypes such as microservices and firmware modules.

## Worked example

Open [`models/SWF4_AttributesAnnotations.sysml`](models/SWF4_AttributesAnnotations.sysml).

1. Find the value types `Money` and `RetryPolicy`. `RetryPolicy` contains a quantity.
2. In `PaymentGateway`, find the two `doc` elements with different locales.
3. Find the comment `timeoutNote`. Hover over it in the editor and check that it is about `timeout`.
4. Find the `@SoftwareComponent` annotations on `PaymentGateway` and `CardTerminal`.
5. Find the action `authorise` and its embedded Python code.

## Common mistakes

- Using a keyword as a name. `language`, `state`, `action`, `port` and `end` are keywords. Choose a different name, such as `implementationLanguage`, or quote the name.
- Writing a quantity without a unit, such as `timeout default 2`. Always give the unit, for example `2 [s]`.
- Using `String` for a value with a fixed set of options. Use an enumeration.
- Using `//` for documentation that must appear in generated documents. Use `doc`.
- Making a value type with identity, such as a user account, an `attribute def`. Use a part or an item instead.

## Exercise

Start from [`models/SWF4_Exercise_Challenge.sysml`](models/SWF4_Exercise_Challenge.sysml).

1. Define an enumeration `Role` with the literals `customer`, `support` and `administrator`.
2. Define an attribute definition `SessionToken` with `tokenText : String`, `role : Role` and a `lifetime` duration.
3. Annotate `LoginService` with `SoftwareComponent` metadata. The owning team is "Identity" and the implementation language is "Go".
4. Add a `doc` comment to `LoginService` in English and in one other language.
5. Add an attribute `sessionTimeout` with the default 15 minutes. Add a named comment about it that explains the choice.
6. Add an optional attribute `currentToken` of type `SessionToken`.

The solution is in [`models/SWF4_Exercise_Solution.sysml`](models/SWF4_Exercise_Solution.sysml).

## Further reading

- Module [S1](../../part2-software-design/S1-method/README.md) defines the metadata that the case study uses for components and protocols.
- Module [S3](../../part2-software-design/S3-requirements/README.md) uses quantities and units in measurable requirements.
- [OMG SysML v2 specification](https://www.omg.org/spec/SysML/), which describes the quantities and units libraries (ISQ and SI)
- [SysML v2 cheat sheet](https://sensmetry.com/sysml-cheatsheet/)
