"
I check the conditions of filters. Most of my tests say for which JSON a condition holds, with `@` for that JSON:

	self assert: '@.a == 1' holdsFor: '{""a"": 1}'
"
Class {
	#name : 'JSONPathFilterTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Filters',
	#package : 'JSONPath-Tests',
	#tag : 'Filters'
}

{ #category : 'asserting' }
JSONPathFilterTest >> assert: aCondition holds: aBoolean for: someJSON [
	"The value is written as JSON, and the condition with @ for it."

	| path holds |
	path := ('$[?{1}]' format: { aCondition }) asJSONPath.
	holds := path hasMatchIn: { (STONJSON fromString: someJSON) }.
	self
		assert: {
				aCondition.
				someJSON.
				holds }
		equals: {
				aCondition.
				someJSON.
				aBoolean }
]

{ #category : 'asserting' }
JSONPathFilterTest >> assert: aCondition holdsFor: someJSON [

	self assert: aCondition holds: true for: someJSON
]

{ #category : 'asserting' }
JSONPathFilterTest >> deny: aCondition holdsFor: someJSON [

	self assert: aCondition holds: false for: someJSON
]

{ #category : 'tests - queries' }
JSONPathFilterTest >> testAbsoluteQuery [

	| json |
	json := STONJSON fromString: '{"limit": 2, "items": [1, 2, 3], "none": []}'.
	self assert: ('$.items[?@ < $.limit]' asJSONPath valuesIn: json) equals: #( 1 ).
	self assert: ('$.items[?@ == $.items[1]]' asJSONPath valuesIn: json) equals: #( 2 ).
	self assert: ('$.items[?$.none]' asJSONPath valuesIn: json) equals: #( 1 2 3 ).
	self assert: ('$.items[?$.none[*]]' asJSONPath valuesIn: json) equals: #(  )
]

{ #category : 'tests - conditions' }
JSONPathFilterTest >> testAndBindsTighterThanOr [

	self assert: '@.a || @.b && @.c' holdsFor: '{"a": 1}'.
	self deny: '(@.a || @.b) && @.c' holdsFor: '{"a": 1}'.
	self assert: '@.a && @.b || @.c' holdsFor: '{"c": 1}'.
	self deny: '@.a && (@.b || @.c)' holdsFor: '{"c": 1}'
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testArraysAreEqualWhenTheirElementsAre [

	self assert: '@.a == @.b' holdsFor: '{"a": [1, [null, {"c": "d"}]], "b": [1.0, [null, {"c": "d"}]]}'.
	{ '{"a": [1, 2], "b": [2, 1]}'. '{"a": [1, 2], "b": [1, 2, 3]}'. '{"a": [1, [2]], "b": [1, [3]]}'.
	'{"a": [1, [2]], "b": [1, 2]}'. '{"a": [], "b": {}}'. '{"a": {}, "b": []}'. '{"a": ["b"], "b": "b"}'. '{"a": [], "b": null}' }
		do: [ :json |
				self deny: '@.a == @.b' holdsFor: json.
				self assert: '@.a != @.b' holdsFor: json ]
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testEqualityDoesNotDependOnTheClassOfTheCollection [

	| objects |
	objects := {
		           Dictionary.
		           OrderedDictionary.
		           SmallDictionary } collect: [ :class |
			           | object |
			           object := class new.
			           object at: 'a' put: (OrderedCollection with: 1 with: 'b').
			           object ].
	objects := objects copyWith: (Dictionary with: #a -> #( 1 #b )).
	self assert: ('$[?@ == $[0]]' asJSONPath valuesIn: objects) size equals: 4.
	self assert: ('$[?@ == $[3]]' asJSONPath valuesIn: objects) size equals: 4
]

{ #category : 'tests - queries' }
JSONPathFilterTest >> testExistenceIsNotTruth [

	#( '{"a": null}' '{"a": false}' '{"a": 0}' '{"a": ""}' '{"a": []}' '{"a": {}}' ) do: [ :json |
			self assert: '@.a' holdsFor: json.
			self deny: '!@.a' holdsFor: json ].
	#( '{}' '"a"' ) do: [ :json |
			self deny: '@.a' holdsFor: json.
			self assert: '!@.a' holdsFor: json ]
]

{ #category : 'tests - queries' }
JSONPathFilterTest >> testFilterOnObject [

	| json |
	json := STONJSON fromString: '{"a": 1, "b": 2, "c": "2"}'.
	self assert: ('$[?@ == 2]' asJSONPath pathsIn: json) equals: #( '$[''b'']' ).
	#( '1' '"abc"' 'null' ) do: [ :value | self deny: ('$[?@ == @]' asJSONPath hasMatchIn: (STONJSON fromString: value)) ]
]

{ #category : 'tests - work' }
JSONPathFilterTest >> testFirstMatchDoesNotReadTheRest [

	| json |
	json := JSONPathWatchedArray on: (1 to: 1000).
	self assert: ('$[?$[*]]' asJSONPath hasMatchIn: json).
	self assert: json reads equals: 2
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testMissingIsNotNull [

	self assert: '@.a == null' holdsFor: '{"a": null}'.
	self deny: '@.a == null' holdsFor: '{}'.
	self assert: '@.a != null' holdsFor: '{}'.
	self assert: '@.a == @.b' holdsFor: '{}'.
	self deny: '@.a == @.b' holdsFor: '{"a": null}'.
	self deny: '@.a != @.b' holdsFor: '{}'
]

{ #category : 'tests - queries' }
JSONPathFilterTest >> testNestedFilter [

	| json |
	json := STONJSON fromString: '[{"tags": [{"n": 1}]}, {"tags": [{"n": 2}, {"n": 3}]}, {}]'.
	self assert: ('$[?@.tags[?@.n > 2]]' asJSONPath pathsIn: json) equals: #( '$[1]' ).
	self assert: ('$[?@.tags[?@.n == $[0].tags[0].n]]' asJSONPath pathsIn: json) equals: #( '$[0]' )
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testNumbersAreComparedAsJSONNumbers [
	"STONJSON reads 1e-1 as a fraction. For Pharo, that is not equal to 0.1."

	#( #( '1' '1.0' ) #( '100' '1e2' ) #( '0.1' '1e-1' ) #( '0.1' '10E-2' ) #( '0' '-0.0' ) #( '0' '0e10' ) #( '1e400' '1e400' )
	   #( '1e-400' '0' ) #( '9007199254740993' '9007199254740993' ) ) do: [ :numbers |
			| json |
			json := '[{1}, {2}]' format: numbers.
			self assert: '@[0] == @[1]' holdsFor: json.
			self assert: ('@[0] == {2} && @[1] == {1}' format: numbers) holdsFor: json.
			self assert: '@[0] <= @[1] && @[0] >= @[1]' holdsFor: json.
			self deny: '@[0] < @[1] || @[0] > @[1]' holdsFor: json ].
	self deny: '@ == 9007199254740992' holdsFor: '9007199254740993'
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testObjectsAreEqualWhenTheirMembersAre [

	self assert: '@.a == @.b' holdsFor: '{"a": {"x": 1, "y": [2]}, "b": {"y": [2], "x": 1}}'.
	{ '{"a": {"x": 1}, "b": {"x": 2}}'. '{"a": {"x": null}, "b": {"y": null}}'. '{"a": {"x": 1}, "b": {"x": 1, "y": 1}}'.
	'{"a": {"x": {"y": 1}}, "b": {"x": {"y": 2}}}'. '{"a": {"x": 1}, "b": 1}' } do: [ :json | self deny: '@.a == @.b' holdsFor: json ]
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testOnlyNumbersAndStringsHaveAnOrder [

	{ '{"a": 1, "b": 2}'. '{"a": -1.5, "b": -1}'. '{"a": "", "b": "a"}'. '{"a": "a", "b": "aa"}'. '{"a": "Z", "b": "a"}' } do: [
			:json |
			self assert: '@.a < @.b && @.a <= @.b && @.b > @.a && @.b >= @.a' holdsFor: json.
			self deny: '@.b < @.a || @.b <= @.a || @.a > @.b || @.a >= @.b' holdsFor: json ].
	{ '{"a": 1, "b": "2"}'. '{"a": null, "b": 1}'. '{"a": false, "b": true}'. '{"a": [1], "b": [2]}'. '{"a": {}, "b": {"x": 1}}'.
	'{"b": 1}' } do: [ :json | self deny: '@.a < @.b || @.a <= @.b || @.a > @.b || @.a >= @.b' holdsFor: json ].
	#( 'null' 'true' '[1]' '{"x": 1}' ) do: [ :value |
			self assert: '@ <= @ && @ >= @' holdsFor: value.
			self deny: '@ < @ || @ > @' holdsFor: value ].
	self assert: '@.a <= @.b' holdsFor: '{}'
]

{ #category : 'tests - work' }
JSONPathFilterTest >> testPartWithoutCurrentNodeIsEvaluatedOnce [
	"Else a filter takes a time quadratic in the size of the JSON. A query stops at the first node when the filter only needs to know that there is one."

	{
		('$.a[*]' -> 1).
		('!$.a[*]' -> 1).
		('$.a[0, 0, *]' -> 1).
		('$.a[*] && $.a[1]' -> 2).
		('$.a[9] == 0 || $.a[1] == 0' -> 2).
		('$.a[0] == @' -> 1).
		('@ == 0 || $.a[*]' -> 1).
		('$.a == $.b' -> 10).
		('$.a != $.b' -> 10).
		('count($.a[*]) > 0' -> 10).
		('count($.a[*]) == @' -> 10).
		('value($.a[*]) == 1' -> 2).
		('length(value($.a[0:1])) == @' -> 1).
		('match($.a[0], "a")' -> 1).
		('search(@, $.a[0])' -> 0) } do: [ :expected |
			| watched json |
			watched := JSONPathWatchedArray on: (1 to: 10).
			json := Dictionary new
				        at: 'a' put: watched;
				        at: 'b' put: (1 to: 10) asArray;
				        at: 'items' put: (1 to: 100) asArray;
				        yourself.
			('$.items[?{1}]' format: { expected key }) asJSONPath nodesIn: json.
			self assert: expected key -> watched reads equals: expected ]
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testPrimitivesOfTwoKindsAreNotEqual [
	"Each value equals itself only."

	| json |
	json := STONJSON fromString: '[null, true, false, 0, 1, "", "null", "1", [], {}]'.
	json withIndexDo: [ :value :index |
			| path |
			path := '$[{1}]' format: { (index - 1) }.
			self assert: (('$[?@ == {1}]' format: { path }) asJSONPath pathsIn: json) equals: { path }.
			self assert: (('$[?@ != {1}]' format: { path }) asJSONPath valuesIn: json) equals: (json copyWithoutIndex: index) ]
]

{ #category : 'tests - comparisons' }
JSONPathFilterTest >> testStringsAreOrderedByCodePoint [
	"U+FF5E comes before U+1D11E, although not in UTF-16. An accent makes another letter, and a letter followed by an accent is two characters."

	self assert: '@.a < @.b' holdsFor: '{"a": "\uFF5E", "b": "\uD834\uDD1E"}'.
	self assert: '@.a > "z"' holdsFor: '{"a": "\u00C9"}'.
	self assert: '@.a == ''𝄞'' && @.a == "\uD834\uDD1E"' holdsFor: '{"a": "\uD834\uDD1E"}'.
	self deny: '@.a == "\u00C9"' holdsFor: '{"a": "E\u0301"}'
]
