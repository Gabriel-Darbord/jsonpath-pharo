"
I check that the benchmarks still run, on small documents. I do not check how long they take: that depends on the machine.
"
Class {
	#name : 'JSONPathBenchmarkTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Benchmarks',
	#package : 'JSONPath-Tests',
	#tag : 'Benchmarks'
}

{ #category : 'tests' }
JSONPathBenchmarkTest >> testMatches [

	| table |
	table := JSONPathBenchmark new
		         size: 100;
		         depth: 100;
		         runs: 1;
		         run.
	#( '| `$.items[*].price` | 100 |' '| `$..*` | 952 |' '| Arrays, `$..*` | 100 |' '| Objects, `$..a` | 100 |'
	   '| Two equal objects, `$[?@ == $[0]]` | 2 |' ) do: [ :row | self assert: (table includesSubstring: row) description: row ]
]
