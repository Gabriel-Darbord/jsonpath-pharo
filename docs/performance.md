# Performance

Two properties matter more than the times:

- **The search stops when it can.** Asking for the first match, or whether there is one, does not look at the rest of the JSON.
- **Depth is not a limit.** The library walks and compares values without recursion, so a value nested a million times deep is not a problem. The cost only depends on the size.

An expression can still ask for a lot of work. `$..[?@..a]` searches all descendants of each descendant. The paths of deeply nested values are long, so `pathsIn:` on all the levels of a deep value takes a time quadratic in the depth.

A query in a filter that starts with `$`, such as `$.limit`, is evaluated once for the whole filter. The same is true for the preparation of a regular expression.

## Times

`JSONPathBenchmark new run` measures these times. The expression is parsed, then evaluated, five times, and the time is the shortest one. "Small documents" are measured by repeating the same work the number of times in the second column.

- The large document is an object with a list of 100,000 items. It has 950,003 values in total. An item is like this: `{"id": 1, "name": "item 1", "price": 0.7, "tags": ["tag 1"], "size": {"w": 1, "h": 1}}`.
- The deep documents have 1,000,000 levels.

Measured in December 2026 with Pharo 14 on a recent laptop with an ARM processor. Compare the lines with each other rather than with another machine.

| Large document | Matches | Milliseconds |
|---|---:|---:|
| `$.items[-1].name` | 1 | 0 |
| `$.items[*].price` | 100000 | 31 |
| `$..price` | 100000 | 152 |
| `$..*` | 950002 | 234 |
| `$.items[?@.price < 10].name` | 10000 | 34 |
| `$.items[?@.price < $.limit].name` | 10000 | 47 |
| `$.items[?@.size.w == 3 && @.size.h == 2]` | 1429 | 85 |
| `$.items[?@.tags == $.items[2].tags]` | 25000 | 70 |
| `$.items[?count(@.tags[*]) == 3]` | 25000 | 56 |
| `$.items[?match(@.name, "item 1[0-9]*5")]` | 1111 | 111 |
| `$.items[?search(@.name, "99")]` | 3691 | 125 |
| `$..[?@.w == 3]` | 10000 | 438 |
| `$..price`, paths | 100000 | 309 |
| `$..price`, first match only | 1 | 0 |

| Deep documents | Matches | Milliseconds |
|---|---:|---:|
| Arrays, `$..*` | 1000000 | 510 |
| Objects, `$..a` | 1000000 | 998 |
| Objects, `$..[?@ == "end"]`, the path of the match | 1 | 1277 |
| Two equal objects, `$[?@ == $[0]]` | 2 | 311 |

| Small documents | Times | Milliseconds |
|---|---:|---:|
| Parse `$.items[?@.price < 10].name` | 100000 | 533 |
| Evaluate `$.size.w` on one item, already parsed | 100000 | 92 |

## What was changed after measuring

- The descent of `..` used to be recursive, and to make a node for each value it met. It now keeps its own list of the values to visit, and makes a node only for the ones that have children. On the documents above, `$..price` went from about 260 to 150 milliseconds. With the recursion, a value one million levels deep took about 3 seconds instead of 1.
- The regular expressions used to work out again, for each character, what each part of the pattern leads to. They now keep it. The slowest test, a pattern with 300 states active at the same time, went from 25 seconds to 1.
