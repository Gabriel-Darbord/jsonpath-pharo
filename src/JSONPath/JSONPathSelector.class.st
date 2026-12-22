"
I select children of a node. A node I do not apply to, such as a string for an index, has nothing to select: that is not an error.

	'$[0]' asJSONPath valuesIn: #( 7 8 ). ""#(7)""
	'$[0]' asJSONPath valuesIn: 'abc'. ""#()""
"
Class {
	#name : 'JSONPathSelector',
	#superclass : 'Object',
	#category : 'JSONPath-Selectors',
	#package : 'JSONPath',
	#tag : 'Selectors'
}

{ #category : 'testing' }
JSONPathSelector class >> isAbstract [

	^ self == JSONPathSelector
]

{ #category : 'testing' }
JSONPathSelector >> isSingular [
	"Whether I select one node at most."

	^ false
]

{ #category : 'evaluating' }
JSONPathSelector >> selectFrom: aNode in: anEvaluation do: aBlock [
	"Evaluate the block with each child of the node that I select, in order."

	^ self subclassResponsibility
]
