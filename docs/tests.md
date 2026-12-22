# Tests

Load the group `Tests` from a clone of the repository:

```smalltalk
Metacello new
	baseline: 'JSONPath';
	repository: 'tonel:///path/to/pharo-jsonpath/src';
	load: 'Tests'
```

Then run the package `JSONPath-Tests`. Some tests read files of the repository, so they need the clone. They find it when you load with Metacello as above, or with Iceberg.

The group also loads [NeoJSON](https://github.com/svenvc/NeoJSON), at a fixed version. The tests evaluate expressions on what it gives and on what STONJSON gives.

## The compliance suite

The folder [`compliance`](../compliance/README.md) holds the [JSONPath compliance test suite](https://github.com/jsonpath-standard/jsonpath-compliance-test-suite), at a fixed commit. `JSONPathComplianceTest` runs it. The test fails when a case fails, and when the number of cases is not the expected one. No case is skipped.

To see each case:

```smalltalk
suite := JSONPathComplianceSuite run.
suite.                          "how many cases passed and failed"
suite casesWithOutcome: #failed.
```

## Benchmarks

```smalltalk
JSONPathBenchmark new run
```

This answers the table of [the page about performance](performance.md), measured on your machine.

## Continuous integration

GitHub Actions runs the tests, with the compliance suite, on every pull request and on every push to `main`. The versions of Pharo that are released run in `ci.yml`. A failure there blocks the merge. The version in development runs in `optional.yml`. It can break because Pharo changed, so a failure there blocks nothing.

A change that touches only the documentation does not run the tests.
