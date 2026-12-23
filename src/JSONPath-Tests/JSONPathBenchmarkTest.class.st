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
	"The last column is the time, which I leave out."

	| table rows |
	table := JSONPathBenchmark new
		         size: 100;
		         depth: 100;
		         runs: 1;
		         run.
	rows := table lines collect: [ :line | (line copyUpToLast: $|) copyUpToLast: $| ].
	self
		assertCollection: rows
		includesAll:
			#( '| `$.items[*].price` | 100 ' '| `$..*` | 952 ' '| Arrays, `$..*` | 100 ' '| Objects, `$..a` | 100 '
			   '| Two equal objects, `$[?@ == $[0]]` | 2 ' '| Remove `$.items[::2]` | 50 ' '| Replace `$.items[*].price` | 100 '
			   '| Write the removal of `$.items[::2]` as JSON Patch | 50 ' '| Refuse to remove `$..*` | 0 '
			   '| Remove `$..[?@ == "end"]` | 1 ' )
]
