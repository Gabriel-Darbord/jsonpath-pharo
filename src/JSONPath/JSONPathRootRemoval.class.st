"
I am signaled for an edit that removes the root of a document. No JSON document would be left. The root can be replaced, with nil for example.

	[ '$' asJSONPath removeIn: #( 1 ) ]
		on: JSONPathRootRemoval
		do: [ :error | error return: nil ]
"
Class {
	#name : 'JSONPathRootRemoval',
	#superclass : 'JSONPathEditError',
	#category : 'JSONPath-Errors',
	#package : 'JSONPath',
	#tag : 'Errors'
}
