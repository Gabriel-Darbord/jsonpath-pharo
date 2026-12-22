# Regular expressions

The functions `match` and `search` take an I-Regexp, the language of [RFC 9485](https://www.rfc-editor.org/rfc/rfc9485.html). It is a small language that means the same in every implementation. The library has its own engine for it. It does not use the regular expressions of Pharo, or PCRE.

| | |
|---|---|
| `abc` | These characters |
| `.` | Any character, except line feed and carriage return |
| `[a-z_]`, `[^a-z]` | One of these characters, one of all the others |
| `\p{Lu}`, `\P{Lu}` | A character of this Unicode category, or not of it. `\p{L}` is every category that starts with `L`. |
| `ab\|cd` | One or the other |
| `(ab)` | A group |
| `a?`, `a*`, `a+` | At most once, any number of times, at least once |
| `a{3}`, `a{3,}`, `a{3,5}` | Three times, at least three times, three to five times |
| `\.`, `\(`, `\n` | An escaped character. Only `( ) * + - . ? [ \ ] ^ { \| }` can be escaped, and `n`, `r`, `t` are line feed, carriage return and tab. |

In an expression, the pattern is a string of JSONPath. A backslash must be written twice: `match(@.name, "\\p{Lu}.*")`.

## What is different from other languages

- `match` is about the whole string and `search` about a part of it. There are no anchors: `^` and `$` are ordinary characters.
- There is no `\d`, `\w`, `\s` or `\b`. Write `[0-9]` or `\p{Nd}` for a digit.
- There is no `(?:a)`, no lazy `a*?`, no reference to a group, and no option to ignore case.

## Patterns that are not allowed

The library checks each pattern. RFC 9535 says that a pattern outside the language is not an error: `match` and `search` do not hold, for any string. This means that a pattern with `\d` finds nothing, and says nothing.

To know what is wrong with a pattern, parse it alone. The error gives the position:

```smalltalk
JSONPathRegexp parse: '\d+'. "Unknown escape, at position 1 of '\d+'"
```

You can also try a pattern on a string:

```smalltalk
(JSONPathRegexp parse: '19[0-9]{2}') matches: '1974'.       "true"
(JSONPathRegexp parse: '19[0-9]{2}') isFoundIn: 'May 1974'. "true"
```

A `JSONPathRegexp` changes while it matches. Do not share one between processes. This is not a problem for a `JSONPath`, which makes its own at each evaluation.

## Unicode

The categories are the ones of a fixed version of Unicode, the same in every version of Pharo. See [`unicode`](../unicode/README.md).

## Time

The engine reads the string once and never goes back. Patterns such as `(a*)*b`, which take an exponential time in many engines, are safe here.
