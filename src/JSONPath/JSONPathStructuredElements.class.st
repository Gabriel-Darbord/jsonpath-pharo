"
I give the elements of an array that have children themselves. I look at an element only when it is asked for.

	(JSONPathStructuredChildren of: (JSONPathNode root: #( 1 #( 2 ) ))) next. ""a JSONPathNode($[1] -> #(2))""
"
Class {
	#name : 'JSONPathStructuredElements',
	#superclass : 'JSONPathStructuredChildren',
	#category : 'JSONPath-Core',
	#package : 'JSONPath',
	#tag : 'Core'
}

{ #category : 'accessing' }
JSONPathStructuredElements >> next [

	[ position < count ] whileTrue: [
			position := position + 1.
			(JSONPathNode isStructured: (node value at: position)) ifTrue: [ ^ node elementAt: position - 1 ] ].
	^ nil
]
