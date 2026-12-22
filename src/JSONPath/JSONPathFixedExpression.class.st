"
I am a part of a filter without `@`: `$.limit`, or `count($.items[*]) > 0`. I give the same whatever the node the filter tests, so I evaluate my expression for the first one only. The evaluation keeps the result, see JSONPathEvaluation.

I keep what the filter needs, not the nodes behind it: to know whether a query selects a node, I stop at the first one.

	'$[?@ == count($[*])]' asJSONPath valuesIn: #( 1 2 3 ). ""#(3)""
"
Class {
	#name : 'JSONPathFixedExpression',
	#superclass : 'JSONPathFilterExpression',
	#instVars : [
		'expression'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathFixedExpression class >> of: aFilterExpression [

	^ self new initializeExpression: aFilterExpression
]

{ #category : 'testing' }
JSONPathFixedExpression >> canBe: aType [

	^ expression canBe: aType
]

{ #category : 'evaluating' }
JSONPathFixedExpression >> holdsFor: aNode in: anEvaluation [

	^ anEvaluation resultOf: self from: [ expression holdsFor: aNode in: anEvaluation ]
]

{ #category : 'initialization' }
JSONPathFixedExpression >> initializeExpression: aFilterExpression [

	expression := aFilterExpression
]

{ #category : 'testing' }
JSONPathFixedExpression >> isFixed [

	^ true
]

{ #category : 'evaluating' }
JSONPathFixedExpression >> nodesFor: aNode in: anEvaluation do: aBlock [
	"Only a function asks for nodes. It is fixed too, as I am its argument, so it asks once and there is nothing to keep."

	expression nodesFor: aNode in: anEvaluation do: aBlock
]

{ #category : 'evaluating' }
JSONPathFixedExpression >> valueFor: aNode in: anEvaluation [

	^ anEvaluation resultOf: self from: [ expression valueFor: aNode in: anEvaluation ]
]
