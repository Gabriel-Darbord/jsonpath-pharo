"
I check the edited documents: what changes, what stays, and what is refused.

	self assert: [ :edit | edit remove: '$[0]' ] changes: '[1, 2]' to: '[2]'

The JSON Patch of an edit is in JSONPathPatchTest.
"
Class {
	#name : 'JSONPathEditTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Edits',
	#package : 'JSONPath-Tests',
	#tag : 'Edits'
}

{ #category : 'asserting' }
JSONPathEditTest >> assert: aBlock changes: aString to: anotherString [
	"The block adds rules to an edit. Check that the original document stays as it was, too."

	| edit json |
	edit := JSONPathEdit new.
	aBlock value: edit.
	json := self json: aString.
	self assert: (edit applyTo: json) equals: (self json: anotherString).
	self assert: json equals: (self json: aString)
]

{ #category : 'asserting' }
JSONPathEditTest >> assert: aBlock on: aString conflictsAt: paths [
	"No block of the edit may run before the conflict is found."

	| edit json |
	edit := JSONPathEdit new.
	aBlock value: edit.
	json := self json: aString.
	self
		should: [ edit planFor: json ]
		raise: JSONPathEditConflict
		withExceptionDo: [ :error | self assertCollection: error paths hasSameElements: paths ].
	self assert: json equals: (self json: aString)
]

{ #category : 'private' }
JSONPathEditTest >> assertNamesAreCopiesIn: aClass replacing: aPath at: aPathInTheResult for: aPathInTheOriginal [
	"The last two paths lead to the same object, before and after the edit."

	| json original plan result patch |
	json := self objectOf: aClass.
	original := NeoJSONWriter toString: json.
	plan := JSONPathEdit new
		        replace: aPath using: [ :node | { node value } ];
		        planFor: json.
	result := NeoJSONWriter toString: plan result.
	patch := NeoJSONWriter toString: plan jsonPatch.
	self changeNameIn: (aPathInTheResult asJSONPath valuesIn: plan result) first.
	self assert: (NeoJSONWriter toString: json) equals: original.
	self changeNameIn: (aPathInTheOriginal asJSONPath valuesIn: json) first.
	self assert: (NeoJSONWriter toString: plan result) equals: result.
	self assert: (NeoJSONWriter toString: plan jsonPatch) equals: patch
]

{ #category : 'private' }
JSONPathEditTest >> changeNameIn: aDictionary [
	"Take the member out first: a name must not change while it is in a dictionary."

	| name |
	name := aDictionary keys detect: [ :each | each = 'email' ].
	aDictionary removeKey: name.
	name at: 1 put: $E
]

{ #category : 'running' }
JSONPathEditTest >> json: aString [

	^ STONJSON fromString: aString
]

{ #category : 'private' }
JSONPathEditTest >> objectOf: aClass [
	"The names are strings that can change, unlike literals."

	^ aClass new
		  at: 'email' copy put: 1;
		  at: 'a' copy put: (aClass new
				   at: 'email' copy put: 2;
				   yourself);
		  yourself
]

{ #category : 'tests - collections' }
JSONPathEditTest >> testArrayClasses [

	{
		{ 1. 2. 3 }.
		(OrderedCollection with: 1 with: 2 with: 3) } do: [ :array |
			self assert: ('$[1]' asJSONPath removeIn: array) equals: (array copyWithout: 2).
			self assert: ('$[1]' asJSONPath replaceIn: array with: 'x') equals: (array copyReplaceAll: { 2 } with: { 'x' }).
			self assert: array asArray equals: #( 1 2 3 ) ].
	{
		(1 to: 3).
		#[ 1 2 3 ].
		(SortedCollection withAll: #( 3 2 1 )) } do: [ :array |
			self assert: ('$[1]' asJSONPath removeIn: array) equals: #( 1 3 ).
			self assert: ('$[1]' asJSONPath replaceIn: array with: 'x') equals: #( 1 'x' 3 ) ]
]

{ #category : 'tests - conflicts' }
JSONPathEditTest >> testConflictMessage [

	self should: [ '$..*' asJSONPath removeIn: #( #( 1 ) ) ] raise: JSONPathEditConflict withExceptionDo: [ :error |
			self assert: error messageText equals: 'Changes in conflict at $[0], $[0][0]'.
			self assert: (error nodes collect: [ :node | node value ]) equals: #( #( 1 ) 1 ) ].
	self
		should: [ '$..*' asJSONPath removeIn: #( #( 1 2 3 4 5 6 ) ) ]
		raise: JSONPathEditConflict
		withExceptionDo: [ :error |
		self assert: error messageText equals: 'Changes in conflict at $[0], $[0][0], $[0][1], $[0][2], $[0][3] and 2 more' ]
]

{ #category : 'tests - collections' }
JSONPathEditTest >> testDictionaryClasses [

	{
		Dictionary.
		OrderedDictionary.
		SmallDictionary.
		NeoJSONObject.
		IdentityDictionary.
		OrderedIdentityDictionary } do: [ :class |
			| object keys result |
			keys := #( z y x w v u ).
			object := class new.
			keys doWithIndex: [ :key :index | object at: key put: index ].
			result := JSONPathEdit new
				          remove: '$[?@ == 2]';
				          replace: '$[?@ == 3]' with: nil;
				          remove: '$.v';
				          replace: '$["u"]' with: 7;
				          applyTo: object.
			self assert: result class equals: class.
			self assert: result size equals: 4.
			self assert: (keys collect: [ :key | result at: key ifAbsent: [ #none ] ]) equals: #( 1 none nil 4 none 7 ).
			self assert: (keys collect: [ :key | object at: key ]) equals: #( 1 2 3 4 5 6 ).
			self
				should: [
						JSONPathEdit new
							remove: '$.z';
							replace: '$.*' with: 2;
							applyTo: object ]
				raise: JSONPathEditConflict
				withExceptionDo: [ :error | self assert: error paths equals: #( '$[''z'']' ) ] ]
]

{ #category : 'tests - several edits' }
JSONPathEditTest >> testDuplicatesAreChangedOnce [

	| count |
	count := 0.
	self
		assert: [ :edit |
				edit replace: '$[0, 0, -2, ?@ == 5]' using: [ :node |
						count := count + 1.
						node value + 1 ] ]
		changes: '[5, 6]'
		to: '[6, 6]'.
	self assert: count equals: 1.
	self assert: [ :edit | edit remove: '$[0, 0]' ] changes: '[1, 2, 3]' to: '[2, 3]'
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testEachNewValueIsACopy [
	"Changing what a plan gave, or the value it was made with, does not change the plan."

	{
		('$' -> [ :document | document ]).
		('$[0]' -> [ :document | document first ]) } do: [ :each |
			| expected given plan answers |
			expected := self json: '{"a": ["x"]}'.
			given := self json: '{"a": ["x"]}'.
			plan := JSONPathEdit new
				        replace: each key using: [ :node | given ];
				        planFor: #( 1 ).
			answers := {
				           [ given ].
				           [ each value value: plan result ].
				           [ plan changes first newValue ].
				           [ plan jsonPatch first at: 'value' ] }.
			answers do: [ :answer |
					| object |
					object := answer value.
					(object at: 'a') first at: 1 put: $y.
					object at: 'b' put: 1 ].
			answers allButFirstDo: [ :answer | self assert: answer value equals: expected ] ]
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testEachResultIsNew [

	| plan |
	plan := JSONPathEdit new
		        replace: '$[0]' with: 1;
		        planFor: (OrderedCollection with: 0).
	plan result add: 2.
	self assert: plan result equals: (OrderedCollection with: 1)
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testEditIsReusable [
	"A rule added later changes no plan already made."

	| edit plan |
	edit := JSONPathEdit new.
	edit remove: '$[0]'.
	plan := edit planFor: #( 1 2 3 ).
	self assert: (edit applyTo: #( 4 5 )) equals: #( 5 ).
	edit remove: '$[1]'.
	self assert: plan result equals: #( 2 3 ).
	self assert: (edit applyTo: #( 1 2 3 )) equals: #( 3 )
]

{ #category : 'tests - conflicts' }
JSONPathEditTest >> testFailedBlock [
	"The rule that fails comes after changes that are ready."

	| json edit |
	json := self json: '{"a": [1, 2, 0], "b": 1}'.
	edit := JSONPathEdit new
		        remove: '$.b';
		        replace: '$.a[*]' using: [ :node | 1 / node value ];
		        yourself.
	self should: [ edit applyTo: json ] raise: ZeroDivide.
	self assert: json equals: (self json: '{"a": [1, 2, 0], "b": 1}')
]

{ #category : 'tests - several edits' }
JSONPathEditTest >> testIndicesAreTheOriginalOnes [

	self
		assert: [ :edit |
				edit
					remove: '$[0]';
					replace: '$[1]' with: 'x';
					remove: '$[2]';
					remove: '$[3][0]' ]
		changes: '[0, 1, 2, [3, 4]]'
		to: '["x", [4]]'
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testInvalidExpression [
	"It is found when the rule is added, before any document."

	self should: [ JSONPathEdit new remove: '$[' ] raise: JSONPathInvalidExpression.
	self should: [ JSONPathEdit new replace: 'a' with: 1 ] raise: JSONPathInvalidExpression
]

{ #category : 'tests - conflicts' }
JSONPathEditTest >> testLocationInsideAnother [

	self
		assert: [ :edit | edit remove: '$..a' ]
		on: '{"a": {"b": {"a": 1}}, "c": {"a": 1}}'
		conflictsAt: #( '$[''a'']' '$[''a''][''b''][''a'']' ).
	self
		assert: [ :edit |
				edit
					replace: '$[1][0][0]' with: 1;
					remove: '$[1]';
					remove: '$[0]' ]
		on: '[1, [[2]]]'
		conflictsAt: #( '$[1]' '$[1][0][0]' ).
	self
		assert: [ :edit |
				edit
					replace: '$' with: 1;
					remove: '$[0]' ]
		on: '[1, 2]'
		conflictsAt: #( '$' '$[0]' )
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testNamesAreCopies [
	"A name taken out of a document can be changed in place. This changes neither the other documents, nor the plan."

	{
		Dictionary.
		OrderedDictionary.
		SmallDictionary.
		NeoJSONObject } do: [ :class |
			self
				assertNamesAreCopiesIn: class
				replacing: '$'
				at: '$[0]'
				for: '$';
				assertNamesAreCopiesIn: class
				replacing: '$'
				at: '$[0].a'
				for: '$.a';
				assertNamesAreCopiesIn: class
				replacing: '$[?@ == 1]'
				at: '$'
				for: '$';
				assertNamesAreCopiesIn: class
				replacing: '$.a'
				at: '$'
				for: '$';
				assertNamesAreCopiesIn: class
				replacing: '$.a.email'
				at: '$.a'
				for: '$.a' ]
]

{ #category : 'tests - collections' }
JSONPathEditTest >> testNamesInIdentityDictionary [
	"A copy of a string is another key for this dictionary, so an edit must not add it."

	| object |
	object := IdentityDictionary new.
	object at: 'a' copy put: 1.
	self assert: ('$[*]' asJSONPath replaceIn: object with: 2) values asArray equals: #( 2 )
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testNoMatchChangesNothing [

	| json |
	json := self json: '{"a": [1]}'.
	{
		('$.b' asJSONPath removeIn: json).
		('$.a[1]' asJSONPath replaceIn: json with: 0).
		('$.a.b' asJSONPath replaceIn: json using: [ :node | self fail ]).
		(JSONPathEdit new applyTo: json) } do: [ :result | self assert: result identicalTo: json ]
]

{ #category : 'tests - collections' }
JSONPathEditTest >> testOneCollectionAtTwoLocations [

	| shared json |
	shared := { 1. 2 }.
	json := {
		        shared.
		        shared.
		        (Dictionary with: 'a' -> shared) }.
	self assert: ('$[0][0]' asJSONPath replaceIn: json with: 9) equals: {
			#( 9 2 ).
			#( 1 2 ).
			(Dictionary with: 'a' -> #( 1 2 )) }.
	self
		assert: (JSONPathEdit new
				 remove: '$[0][0]';
				 remove: '$[1][1]';
				 replace: '$[2].a[*]' using: [ :node | node path ];
				 applyTo: json)
		equals: {
				#( 2 ).
				#( 1 ).
				(Dictionary with: 'a' -> #( '$[2][''a''][0]' '$[2][''a''][1]' )) }.
	self assert: shared equals: #( 1 2 )
]

{ #category : 'tests - collections' }
JSONPathEditTest >> testOrderOfMembers [

	| object |
	object := OrderedDictionary new.
	20 to: 1 by: -1 do: [ :each | object at: each printString put: each ].
	self
		assert: (JSONPathEdit new
				 remove: '$["19", "3"]';
				 replace: '$["20", "7"]' with: 0;
				 applyTo: object) keys asArray
		equals: (object keys asArray copyWithoutAll: #( '19' '3' ))
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testPlanEvaluatesNothingAgain [

	| count json plan |
	count := 0.
	json := JSONPathWatchedArray on: #( 1 2 3 ).
	plan := JSONPathEdit new
		        replace: '$[*]' using: [ :node | count := count + 1 ];
		        planFor: json.
	self assert: count equals: 3.
	count := json reads.
	2 timesRepeat: [
			self assert: plan result equals: #( 1 2 3 ).
			plan jsonPatch.
			plan changes ].
	self assert: json reads equals: count
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testPlanIsForItsSnapshot [
	"The document changes in place after the plan is made."

	| json plan |
	json := OrderedCollection with: 1 with: (Dictionary with: 'a' -> 1) with: 3.
	plan := JSONPathEdit new
		        remove: '$[0]';
		        replace: '$[1].a' with: 2;
		        planFor: json.
	json second at: 'b' put: 5.
	json
		removeFirst;
		addLast: 4.
	self assert: plan result equals: (OrderedCollection with: (Dictionary with: 'a' -> 2) with: 3).
	self assert: (STONJSON toString: plan jsonPatch) equals: '[{"op":"replace","path":"/1/a","value":2},{"op":"remove","path":"/0"}]'
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testPreview [

	| plan changes |
	plan := JSONPathEdit new
		        remove: '$.a[0, 0, 2]';
		        replace: '$.a[1]' with: nil;
		        planFor: (self json: '{"a": [7, 8, 9]}').
	changes := plan changes.
	self assert: (changes collect: [ :each | each path ]) equals: #( '$[''a''][0]' '$[''a''][2]' '$[''a''][1]' ).
	self assert: (changes collect: [ :each | each operation ]) equals: #( #remove #remove #replace ).
	self assert: (changes collect: [ :each | each oldValue ]) equals: #( 7 9 8 ).
	self assert: (changes collect: [ :each | each isRemoval ]) equals: #( true true false ).
	self assert: changes last newValue isNil.
	self assert: changes first newValue identicalTo: JSONPathNothing uniqueInstance.
	self assert: plan hasChanges.
	self deny: (JSONPathEdit new planFor: 1) hasChanges
]

{ #category : 'tests - plan' }
JSONPathEditTest >> testPrinting [

	| plan |
	plan := JSONPathEdit new
		        remove: '$[0]';
		        replace: '$[1]' with: 9;
		        planFor: #( 7 8 ).
	self assert: (plan changes collect: [ :each | each printString ]) equals: #( 'remove $[0]: 7' 'replace $[1]: 8 -> 9' ).
	self assert: plan printString equals: 'a JSONPathEditPlan(2 changes)'.
	self
		assert: (JSONPathEdit new
				 remove: '$[0]';
				 planFor: #( 1 )) printString
		equals: 'a JSONPathEditPlan(1 change)'
]

{ #category : 'tests - several edits' }
JSONPathEditTest >> testRedaction [
	"The example of docs/edits.md. The member expired can be false, true, or not there."

	self
		assert: [ :edit |
				edit
					remove: '$.customers[?@.expired == true]';
					replace: '$.customers[?@.expired != true].email' using: [ :node | '***@' , (node value copyAfter: $@) ];
					replace: '$.note' with: nil ]
		changes:
		'{"customers": [{"email": "ann@example.org", "expired": false}, {"email": "bob@example.org", "expired": true}, {"email": "eve@example.com"}], "note": "call Ann"}'
		to: '{"customers": [{"email": "***@example.org", "expired": false}, {"email": "***@example.com"}], "note": null}'
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testRemove [

	self assert: [ :edit | edit remove: '$..a' ] changes: '{"a": 1, "b": [{"a": 2}, 3]}' to: '{"b": [{}, 3]}'.
	self assert: [ :edit | edit remove: '$[0, 2, -1]' ] changes: '[0, 1, 2, 3, 4]' to: '[1, 3]'.
	self assert: [ :edit | edit remove: '$[::-2]' ] changes: '[0, 1, 2, 3, 4]' to: '[1, 3]'.
	self assert: [ :edit | edit remove: '$.*' ] changes: '[[1], [1]]' to: '[]'.
	self assert: ('$[0]' asJSONPath removeIn: #( 1 2 )) equals: #( 2 )
]

{ #category : 'tests - collections' }
JSONPathEditTest >> testRemoveManyElements [
	"Every second element of a long array."

	| array result |
	array := (1 to: 100000) asArray.
	result := '$[::2]' asJSONPath removeIn: array.
	self assert: result equals: (2 to: 100000 by: 2) asArray.
	self assert: array equals: (1 to: 100000) asArray.
	self assert: ('$[::2]' asJSONPath removeIn: array asOrderedCollection) asArray equals: result
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testReplaceKeepingTheOldValue [

	self assert: [ :edit | edit replace: '$.a' using: [ :node | { node value } ] ] changes: '{"a": {"b": 1}}' to: '{"a": [{"b": 1}]}'
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testReplaceUsingABlock [

	self
		assert: [ :edit | edit replace: '$..price' using: [ :node | node value * 2 ] ]
		changes: '[{"price": 1}, {"price": 5, "name": "b"}]'
		to: '[{"price": 2}, {"price": 10, "name": "b"}]'.
	self assert: [ :edit | edit replace: '$[*]' using: [ :node | node path ] ] changes: '[1, 2]' to: '["$[0]", "$[1]"]'.
	self assert: ('$[*]' asJSONPath replaceIn: #( 1 2 ) using: [ :node | node key ]) equals: #( 0 1 )
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testReplaceWithABlockIsAValue [
	"Only replace:using: evaluates a block."

	| block |
	block := [ 1 ].
	self assert: ('$[0]' asJSONPath replaceIn: #( 1 ) with: block) first identicalTo: block
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testReplaceWithACollection [
	"Each match gets its own copy."

	| value result |
	value := self json: '{"b": [[1], {}, "x"]}'.
	result := '$[*]' asJSONPath replaceIn: #( 1 2 ) with: value.
	self assert: result equals: {
			value.
			value }.
	(result first at: 'b') first at: 1 put: 0.
	self assert: result second equals: value.
	self assert: (STONJSON toString: result) equals: '[{"b":[[0],{},"x"]},{"b":[[1],{},"x"]}]'
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testReplaceWithAValue [

	self
		assert: [ :edit | edit replace: '$..a' with: 'x' ]
		changes: '{"a": 1, "b": [{"a": [2]}, 3]}'
		to: '{"a": "x", "b": [{"a": "x"}, 3]}'.
	self assert: ('$[1]' asJSONPath replaceIn: #( 1 2 ) with: 7) equals: #( 1 7 )
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testReplaceWithNull [
	"nil is a value, and does not remove anything."

	self assert: [ :edit | edit replace: '$.a' with: nil ] changes: '{"a": 1, "b": 2}' to: '{"a": null, "b": 2}'.
	self assert: [ :edit | edit replace: '$[0]' using: [ :node | nil ] ] changes: '[1, 2]' to: '[null, 2]'.
	self assert: [ :edit | edit remove: '$[?@ == null]' ] changes: '[null, 2, null]' to: '[2]'
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testReplaceWithTheKey [
	"The key is a copy. Changing it in the edited document changes neither the expression, nor the plan, nor the original document."

	| json |
	json := self json: '{"email": "a", "Email": "b"}'.
	#( '$.email' '$[?@ == "a"]' ) do: [ :expression |
			| path keys plan |
			path := expression asJSONPath.
			keys := OrderedCollection new.
			plan := JSONPathEdit new
				        replace: path using: [ :node | keys add: node key ];
				        planFor: json.
			keys first at: 1 put: $E.
			(plan result at: 'email') at: 1 put: $E.
			self assert: (path valuesIn: json) equals: #( 'a' ).
			self assert: (path removeIn: json) equals: (self json: '{"Email": "b"}').
			self assert: plan result equals: (self json: '{"email": "email", "Email": "b"}').
			self assert: (STONJSON toString: plan jsonPatch) equals: '[{"op":"replace","path":"/email","value":"email"}]' ]
]

{ #category : 'tests - one edit' }
JSONPathEditTest >> testRoot [

	self assert: [ :edit | edit replace: '$' with: 1 ] changes: '{"a": 1}' to: '1'.
	self assert: [ :edit | edit replace: '$' with: nil ] changes: '1' to: 'null'.
	#( '[1]' '{}' '1' 'null' ) do: [ :string |
			| json |
			json := self json: string.
			self should: [ '$' asJSONPath removeIn: json ] raise: JSONPathRootRemoval.
			self assert: json equals: (self json: string) ]
]

{ #category : 'tests - several edits' }
JSONPathEditTest >> testRulesReadTheOriginalDocument [
	"Each rule reads what the other one changes, and the order of the rules changes nothing."

	| rules |
	rules := {
		         [ :edit | edit replace: '$[?@.b == 1].a' with: 2 ].
		         [ :edit | edit replace: '$[?@.a == 1].b' using: [ :node | node value + 10 ] ] }.
	{
		rules.
		rules reversed } do: [ :each |
		self assert: [ :edit | each do: [ :rule | rule value: edit ] ] changes: '[{"a": 1, "b": 1}]' to: '[{"a": 2, "b": 11}]' ]
]

{ #category : 'tests - several edits' }
JSONPathEditTest >> testSeveralRules [

	self
		assert: [ :edit |
				edit
					replace: '$.customers[*].email' with: '***';
					remove: '$.items[?@.expired == true]' ]
		changes:
		'{"customers": [{"email": "a", "id": 1}, {"id": 2}], "items": [{"expired": true}, {"expired": false}, {"expired": true}]}'
		to: '{"customers": [{"email": "***", "id": 1}, {"id": 2}], "items": [{"expired": false}]}'
]

{ #category : 'tests - conflicts' }
JSONPathEditTest >> testTwoRulesAtOneLocation [

	self
		assert: [ :edit |
				edit
					replace: '$[0]' using: [ :node | self fail ];
					remove: '$[?@ == 1]' ]
		on: '[1, 2, 1]'
		conflictsAt: #( '$[0]' ).
	self
		assert: [ :edit |
				edit
					remove: '$.*';
					remove: '$.a' ]
		on: '{"a": 1, "b": 1}'
		conflictsAt: #( '$[''a'']' )
]

{ #category : 'tests - collections' }
JSONPathEditTest >> testUntouchedValuesAreShared [

	| json result |
	json := self json: '{"a": [1], "b": {"c": 1, "d": [2]}}'.
	result := '$.b.c' asJSONPath removeIn: json.
	self assert: (result at: 'a') identicalTo: (json at: 'a').
	self assert: ((result at: 'b') at: 'd') identicalTo: ((json at: 'b') at: 'd').
	self deny: (result at: 'b') identicalTo: (json at: 'b')
]
