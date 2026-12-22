# Write expressions

An expression starts with `$`, the whole JSON. Each segment after it goes one step down.

## Selectors

| | |
|---|---|
| Names | `$.store`, `$['store']`, `$["store"]` |
| Indices | `$[0]` for the first element, `$[-1]` for the last |
| Wildcards | `$.*`, `$[*]`: all members or elements |
| Slices | `$[1:3]`, `$[:2]`, `$[::-1]`: from a start to an end, which is not included, with a step |
| Filters | `$[?@.price < 10]`: the members or elements for which the condition holds |
| Descendants | `$..price`, `$..[0]`, `$..*`: at any depth |
| Several selectors | `$[0, -1, 'name', 2:4]`: the matches of the first one, then of the second one, and so on |

A selector that does not fit a value selects nothing. For example, a string has no element `[0]`.

## Filters

In a filter, `@` is the value being tested. `$` is still the whole JSON:

```
$.books[?@.price < $.limit]
```

A condition is one of these:

- **A query**, such as `@.isbn`. It holds when the query selects something. The value does not matter: `@.isbn` holds for a book whose `isbn` is `null` or `false`.
- **A comparison**, with `==`, `!=`, `<`, `<=`, `>` or `>=`. Each side is a number, a string, `true`, `false`, `null`, a query or a function. A query in a comparison must be one that cannot select two values: only names and indices, such as `@.tags[0]`.
- **A function** that answers whether something holds: `match` or `search`.

Conditions are combined with `!`, `&&` and `||`. `!` applies first, then `&&`, then `||`. Parentheses change the order. A comparison needs parentheses to be negated: `!(@.price < 10)`.

## How values are compared

The rules are the ones of RFC 9535. They are not always the ones of Pharo.

- **Missing values.** A query that selects nothing has no value. `@.a == @.b` holds when both are missing. A missing value is not `null`: `@.a == null` holds only when `a` is there and is `null`.
- **Numbers** are compared by their value. `1`, `1.0` and `1e0` are equal, whatever the class of the number in Pharo. Two integers are compared exactly. In other cases, the two numbers are compared as doubles (IEEE 754), the numbers that most JSON programs use. So `0.1` equals the fraction 1/10, which STONJSON gives for `1e-1`.
- **Strings** are compared character by character, by code point. A letter with an accent, and the same letter followed by an accent character, are different strings.
- **Arrays** are equal when they have equal elements in the same order.
- **Objects** are equal when they have the same names, with equal values. The order of the members does not matter.
- **Two kinds of values** are never equal: `1 == "1"` does not hold.
- **Order.** `<` and `>` hold only between two numbers or two strings. For other values, `<=` and `>=` hold when the two values are equal: `null <= null` holds, and `false <= true` does not.

## Functions

| Function | Answer |
|---|---|
| `length(value)` | The number of characters of a string, of elements of an array, or of members of an object. Other values have no length. |
| `count(query)` | How many values the query selects |
| `value(query)` | The value that the query selects, when it selects exactly one |
| `match(string, pattern)` | Whether the whole string matches the regular expression |
| `search(string, pattern)` | Whether a part of the string matches the regular expression |

Examples:

```
$.books[?length(@.title) > 10]
$.books[?count(@.authors[*]) == 2]
$.books[?value(@..isbn) == "0-19-283409-2"]
$.books[?match(@.date, "19[0-9]{2}")]
```

The first three give a value, which must be compared. The last two are conditions, which cannot be compared. The library checks this, and the arguments, when it parses the expression. `length(@.*)` is invalid, because `@.*` can select several values.

`length` and `value` can have no result. The result is then a missing value, as above: it equals only another missing value.

See [regular expressions](regular-expressions.md) for the patterns of `match` and `search`.
