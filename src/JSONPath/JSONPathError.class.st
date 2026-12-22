"
I am signaled for an expression that cannot be parsed. I know the expression and the position in it where parsing stopped, counted from 1. The position is one past the size of the expression when it ends too early.

Handle me for any expression that gives no path, or one of my subclasses to tell an invalid expression from one this library does not support.
"
Class {
	#name : 'JSONPathError',
	#superclass : 'Error',
	#instVars : [
		'expression',
		'position'
	],
	#category : 'JSONPath-Errors',
	#package : 'JSONPath',
	#tag : 'Errors'
}

{ #category : 'testing' }
JSONPathError class >> isAbstract [

	^ self == JSONPathError
]

{ #category : 'signaling' }
JSONPathError class >> signal: aReason in: anExpression at: aPosition [

	^ self new
		  initializeExpression: anExpression position: aPosition;
		  signal: ('{1}, at position {2} of {3}' format: {
					   aReason.
					   aPosition.
					   anExpression printString })
]

{ #category : 'accessing' }
JSONPathError >> expression [

	^ expression
]

{ #category : 'initialization' }
JSONPathError >> initializeExpression: aString position: anInteger [

	expression := aString.
	position := anInteger
]

{ #category : 'accessing' }
JSONPathError >> position [

	^ position
]
