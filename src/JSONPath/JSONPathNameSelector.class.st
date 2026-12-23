"
I select the member of an object that has my name: `.name`, `['name']` or `[""name""]`.

	'$.a' asJSONPath valuesIn: (Dictionary with: 'a' -> 1). ""#(1)""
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
	"A symbol finds a member in every kind of dictionary. One that compares its keys by identity, such as an IdentityDictionary, does not find a symbol from a string. In the others, a symbol and a string with the same characters are equal."

	name := aString asSymbol
]

{ #category : 'testing' }
JSONPathNameSelector >> isSingular [

	^ true
]

{ #category : 'evaluating' }
JSONPathNameSelector >> selectFrom: aNode in: anEvaluation do: aBlock [

	aNode memberAt: name ifPresent: aBlock
]
