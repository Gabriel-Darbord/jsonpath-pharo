"
I put another value at a location that exists in the document.

	JSONPathEdit new
		replace: '$[0]' with: nil;
		applyTo: #( 1 2 ). ""#(nil 2)""
"
Class {
	#name : 'JSONPathReplacement',
	#superclass : 'JSONPathChange',
	#instVars : [
		'newValue'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'instance creation' }
JSONPathReplacement class >> node: aNode newValue: aValue [

	^ (self node: aNode) initializeNewValue: aValue
]

{ #category : 'converting' }
JSONPathReplacement >> asPatchOperation [

	^ super asPatchOperation
		  at: 'value' put: newValue;
		  yourself
]

{ #category : 'initialization' }
JSONPathReplacement >> initializeNewValue: aValue [

	newValue := aValue
]

{ #category : 'accessing' }
JSONPathReplacement >> newValue [

	^ newValue
]

{ #category : 'accessing' }
JSONPathReplacement >> operation [

	^ #replace
]

{ #category : 'printing' }
JSONPathReplacement >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPutAll: ' -> ';
		print: newValue
]
