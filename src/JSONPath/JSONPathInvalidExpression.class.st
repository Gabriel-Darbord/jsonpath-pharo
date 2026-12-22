"
I am signaled for an expression that RFC 9535 does not allow, or for a regular expression that RFC 9485 does not allow.

	[ JSONPath parse: '$.books[0,]' ]
		on: JSONPathInvalidExpression
		do: [ :error | error position ] ""11""

I know the expression and the position in it of what is wrong, counted from 1. The position is one past the size of the expression when it ends too early.
"
Class {
	#name : 'JSONPathInvalidExpression',
	#superclass : 'Error',
	#instVars : [
		'expression',
		'position'
	],
	#category : 'JSONPath-Errors',
	#package : 'JSONPath',
	#tag : 'Errors'
}

{ #category : 'signaling' }
JSONPathInvalidExpression class >> signal: aReason in: anExpression at: aPosition [

	^ self new
		  initializeExpression: anExpression position: aPosition;
		  signal: ('{1}, at position {2} of {3}' format: {
						   aReason.
						   aPosition.
						   anExpression printString })
]

{ #category : 'accessing' }
JSONPathInvalidExpression >> expression [

	^ expression
]

{ #category : 'initialization' }
JSONPathInvalidExpression >> initializeExpression: aString position: anInteger [

	expression := aString.
	position := anInteger
]

{ #category : 'accessing' }
JSONPathInvalidExpression >> position [

	^ position
]
