"
I remove a member of an object or an element of an array.

	JSONPathEdit new
		remove: '$[0]';
		applyTo: #( 1 2 ). ""#(2)""

I have no new value. I answer a JSONPathNothing for it, as nil is a value: null.
"
Class {
	#name : 'JSONPathRemoval',
	#superclass : 'JSONPathChange',
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'testing' }
JSONPathRemoval >> isRemoval [

	^ true
]

{ #category : 'accessing' }
JSONPathRemoval >> newValue [
	"There is none. nil would be the value null."

	^ JSONPathNothing uniqueInstance
]

{ #category : 'accessing' }
JSONPathRemoval >> operation [

	^ #remove
]
