# Changelog

## Unreleased

### Added

- **Expressions of RFC 9535, evaluated on parsed JSON**: names, indices, wildcards, slices, filters, descendants, and several selectors in one segment. Every case of the compliance suite passes.
- **Filters** with existence tests, comparisons, `&&`, `||`, `!` and parentheses. A missing member and a null member are different.
- **The functions `length`, `count`, `value`, `match` and `search`.** Their arguments and the use of their result are checked when the expression is parsed.
- **Regular expressions of RFC 9485**, with their own engine and the categories of Unicode 17.0.0. `JSONPathRegexp` tells what is wrong with a pattern.
- **`String>>asJSONPath` and `JSONPath`**, which give the values, the paths or the nodes of the matches, the first match, or whether there is one.
- **`removeIn:`, `replaceIn:with:` and `replaceIn:using:`**, which answer a document with the matches removed or replaced, and leave the original as it is.
- **`JSONPathEdit`**, which makes several changes at once. Its plan shows each change before it is made. Changes that exclude each other signal `JSONPathEditConflict` with their paths, and removing the root signals `JSONPathRootRemoval`.
- **JSON Patch**: a plan writes its changes as RFC 6902, for another program to apply. `JSONPathNode>>pointer` answers the JSON Pointer of a match.
- **`JSONPathInvalidExpression`**, signaled for an invalid expression with the position of the problem.
- **`JSONPathBenchmark`**, which measures expressions and edits on large and deeply nested documents.
