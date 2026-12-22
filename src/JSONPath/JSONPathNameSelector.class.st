"
I select the member of an object that has my name: `.name`, `['name']` or `[""name""]`.
"
Class {
	#name : 'JSONPathNameSelector',
	#superclass : 'JSONPathSelector',
	#instVars : [
		'name'
	],
	#category : 'JSONPath-Selectors',
	#package : 'JSONPath',
	#tag : 'Selectors'
}

{ #category : 'instance creation' }
JSONPathNameSelector class >> named: aString [

	^ self new initializeName: aString
]

{ #category : 'initialization' }
JSONPathNameSelector >> initializeName: aString [

	name := aString
]

{ #category : 'evaluating' }
JSONPathNameSelector >> selectFrom: aNode do: aBlock [

	aNode memberAt: name ifPresent: aBlock
]
