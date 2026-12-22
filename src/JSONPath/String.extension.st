Extension { #name : 'String' }

{ #category : '*JSONPath' }
String >> asJSONPath [
	"Answer the JSONPath expression I am. Signal JSONPathInvalidExpression when I am none.

	('$.a[1:]' asJSONPath valuesIn: (STONJSON fromString: '{""a"": [1, 2, 3]}')) >>> #( 2 3 )"

	^ JSONPath parse: self
]
