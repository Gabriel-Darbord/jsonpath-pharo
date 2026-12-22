"
I am a function of RFC 9535 applied to its arguments in a filter: `length(@.title)`.

Each of my subclasses is one function. Its class side says its name, the types of its parameters and the type of its result, see JSONPathFilterExpression. The parser checks them, so that a function only gets arguments of the types it declares.

	'$[?length(@) == 2]' asJSONPath valuesIn: #( 'a' 'ab' ). ""#('ab')""
"
Class {
	#name : 'JSONPathFunction',
	#superclass : 'JSONPathFilterExpression',
	#instVars : [
		'arguments'
	],
	#category : 'JSONPath-Functions',
	#package : 'JSONPath',
	#tag : 'Functions'
}

{ #category : 'instance creation' }
JSONPathFunction class >> arguments: aCollection [

	^ self new initializeArguments: aCollection
]

{ #category : 'accessing' }
JSONPathFunction class >> functionName [
	"Answer nil for a class that is not a function by itself."

	^ nil
]

{ #category : 'testing' }
JSONPathFunction class >> isAbstract [

	^ self functionName isNil
]

{ #category : 'accessing' }
JSONPathFunction class >> named: aString ifNone: aBlock [

	^ self allSubclasses detect: [ :each | each functionName = aString ] ifNone: aBlock
]

{ #category : 'accessing' }
JSONPathFunction class >> parameterTypes [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JSONPathFunction class >> resultType [

	^ self subclassResponsibility
]

{ #category : 'testing' }
JSONPathFunction >> canBe: aType [

	^ aType = self class resultType
]

{ #category : 'testing' }
JSONPathFunction >> hasOnlyFixedParts [

	^ arguments allSatisfy: [ :argument | argument isFixed ]
]

{ #category : 'initialization' }
JSONPathFunction >> initializeArguments: aCollection [

	arguments := aCollection
]
