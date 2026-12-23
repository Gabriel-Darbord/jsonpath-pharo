# Performance

Two properties matter more than the times:

- **The search stops when it can.** Asking for the first match, or whether there is one, does not search the rest of the JSON. When `..` goes into an object, it reads the members in groups, so it can look at some members after the match. The time depends on where the match is, not on the size of the object.
- **Depth is not a limit.** The library walks and compares values without recursion, so a value nested a million times deep is not a problem. The cost only depends on the size.

An expression can still ask for a lot of work. `$..[?@..a]` searches all descendants of each descendant. The paths of deeply nested values are long, so `pathsIn:` on all the levels of a deep value takes a time quadratic in the depth.

A part of a filter without `@`, such as `$.limit` or `count($.items[*]) > 0`, gives the same result for each value the filter tests. It is evaluated once. The same is true for the preparation of a regular expression.

## Edits

An edit costs the evaluation of its expressions, then some work for each change and for each object or array around a change. The values that no change touches are not copied, however many there are.

- Each object or array that holds a change is copied once for the plan and written once for the result. All the changes in one array are made together, so the array is not made again for each element that goes.
- The changes of one object or array are cheap. Changes in many small objects cost more, because each object is copied with the names of its members.
- Depth is not a limit here either. One change at the bottom of a deep document copies every level above it.
- Conflicts are found before any copy is made. The cost is the one of the evaluation and of the list of locations.
- The pointers of a JSON Patch, like the paths, are as long as the depth of their values.

## Times

`JSONPathBenchmark new run` measures these times. The expression is parsed, then evaluated, five times, and the time is the shortest one. For an edit, the time is the one of the plan and of the edited document together. "Small documents" are measured by repeating the same work the number of times in the second column.

- The large document is an object with a list of 100,000 items. It has 950,003 values in total. An item is like this: `{"id": 1, "name": "item 1", "price": 0.7, "tags": ["tag 1"], "size": {"w": 1, "h": 1}}`.
- The deep documents have 1,000,000 levels.

Measured in December 2026 with Pharo 14 on a recent laptop with an ARM processor. Compare the lines with each other rather than with another machine.

| Large document | Matches | Milliseconds |
|---|---:|---:|
| `$.items[-1].name` | 1 | 0 |
| `$.items[*].price` | 100000 | 30 |
| `$..price` | 100000 | 195 |
| `$..*` | 950002 | 293 |
| `$.items[?@.price < 10].name` | 10000 | 36 |
| `$.items[?@.price < $.limit].name` | 10000 | 48 |
| `$.items[?@.size.w == 3 && @.size.h == 2]` | 1429 | 99 |
| `$.items[?@.tags == $.items[2].tags]` | 25000 | 73 |
| `$.items[?count(@.tags[*]) == 3]` | 25000 | 61 |
| `$.items[?count($.items[*]) == @.id]` | 1 | 57 |
| `$.items[?match(@.name, "item 1[0-9]*5")]` | 1111 | 134 |
| `$.items[?search(@.name, "99")]` | 3691 | 157 |
| `$..[?@.w == 3]` | 10000 | 505 |
| `$.items[?$..price]`, first match only | 1 | 0 |
| `$..price`, paths | 100000 | 386 |
| `$..price`, first match only | 1 | 0 |

| Deep documents | Matches | Milliseconds |
|---|---:|---:|
| Arrays, `$..*` | 1000000 | 648 |
| Objects, `$..a` | 1000000 | 1516 |
| Objects, `$..[?@ == "end"]`, the path of the match | 1 | 1840 |
| Two equal objects, `$[?@ == $[0]]` | 2 | 296 |

| Small documents | Times | Milliseconds |
|---|---:|---:|
| Parse `$.items[?@.price < 10].name` | 100000 | 678 |
| Evaluate `$.size.w` on one item, already parsed | 100000 | 99 |
| Match `a{10000}`, one string of 10,000 characters | 1 | 63 |

| Edits of the large document | Changes | Milliseconds |
|---|---:|---:|
| Remove `$.items[-1]` | 1 | 1 |
| Remove `$.items[::2]` | 50000 | 61 |
| Remove `$.items[*].price` | 100000 | 1427 |
| Replace `$.items[*].price` | 100000 | 1323 |
| Write the removal of `$.items[::2]` as JSON Patch | 50000 | 131 |
| Refuse to remove `$..*` | 0 | 2986 |

| Edits of a deep document | Changes | Milliseconds |
|---|---:|---:|
| Remove `$..[?@ == "end"]` | 1 | 6849 |
| Refuse to remove `$..a` | 0 | 5498 |

## What was changed after measuring

- The descent of `..` used to be recursive, and to make a node for each value it met. It now keeps its own list of the values to visit, and makes a node only for the ones that have children. On the documents above, `$..price` went from about 260 to 150 milliseconds. With the recursion, a value one million levels deep took about 3 seconds instead of 1.
- The regular expressions used to work out again, for each character, what each part of the pattern leads to. They now keep it. The slowest test, a pattern with 300 states active at the same time, went from 25 seconds to 1.
- Only the queries that start with `$` used to be evaluated once, and all their nodes were kept. A function or a comparison of such queries was evaluated again for each value. Now the result is kept, and not the nodes. On an array of 16,000 elements, `$[?count($[*]) > 0]` went from 870 milliseconds to 2. A test such as `$[?$[*]]` now stops at the first node.
- The states of a repetition with a fixed count, such as `a{8000}`, used to have the same hash, so looking for one of them compared it with many others. For a string of 8,000 characters, `a{8000}` went from 4.4 seconds to 0.03, and `(a|b){8000}` from 15 seconds to 0.04.
- When `..` went into an object, it used to read all the members before it visited the first one. It now reads them in groups, as it already read arrays one element at a time. On an object of 1,000,000 members, `hasMatchIn:` with `$..[0]` went from about 330 milliseconds to less than 1 when the first member matches. A group starts again from the first member, so finding all the matches in such an object went from about 0.8 seconds to 1.1.
