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
		  at: 'value' put: self newValue;
		  yourself
]

{ #category : 'initialization' }
JSONPathReplacement >> initializeNewValue: aValue [
	"The one who gave the value can still change it."

	newValue := JSONPathNode separateCopyOf: aValue
]

{ #category : 'accessing' }
JSONPathReplacement >> newValue [
	"Answer a new copy each time. So changing an edited document changes neither my plan nor the other documents it gives, and a value put at several places is not shared: STONJSON does not write a document that holds the same collection twice."

	^ JSONPathNode separateCopyOf: newValue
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
