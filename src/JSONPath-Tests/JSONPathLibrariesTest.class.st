"
I check that an expression has the same matches whatever reads the JSON: STONJSON, or NeoJSON with each choice of classes for objects, arrays and names.
"
Class {
	#name : 'JSONPathLibrariesTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Core',
	#package : 'JSONPath-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
JSONPathLibrariesTest >> json [

	^ '{"store": {"book": [

		{"title": "Emma", "price": 8, "tags": []},
		{"title": "Émile \uD834\uDD1E", "price": 12.5, "isbn": null},
		{"title": "Ivanhoe", "price": 1e1, "sold": true, "": {"a.b": "''"}}]}}'
]

{ #category : 'running' }
JSONPathLibrariesTest >> readers [
	"Each reads a JSON string in a way a program can choose."

	^ {
		  [ :string | STONJSON fromString: string ].
		  [ :string | NeoJSONReader fromString: string ].
		  [ :string |
			  (NeoJSONReader on: string readStream)
				  mapClass: OrderedDictionary;
				  next ].
		  [ :string |
			  (NeoJSONReader on: string readStream)
				  propertyNamesAsSymbols: true;
				  next ].
		  [ :string |
			  (NeoJSONReader on: string readStream)
				  propertyNamesAsSymbols: true;
				  mapClass: IdentityDictionary;
				  next ].
		  [ :string |
			  (NeoJSONReader on: string readStream)
				  propertyNamesAsSymbols: true;
				  mapClass: OrderedIdentityDictionary;
				  next ].
		  [ :string |
			  (NeoJSONReader on: string readStream)
				  listClass: OrderedCollection;
				  mapClass: OrderedDictionary;
				  next ].
		  [ :string | NeoJSONObject fromString: string ] }
]

{ #category : 'tests' }
JSONPathLibrariesTest >> testNumbers [
	"The readers do not give the same class for each number."

	| string |
	string := '[1, 1.0, 1e0, 10e-1, 0.1e1, 2, "1", true]'.
	self readers do: [ :reader |
		self assert: ('$[?@ == 1]' asJSONPath pathsIn: (reader value: string)) equals: #( '$[0]' '$[1]' '$[2]' '$[3]' '$[4]' ) ]
]

{ #category : 'tests' }
JSONPathLibrariesTest >> testSameEdits [
	"The text of the patch is the same, but for the order of the members in a Dictionary."

	| edit |
	edit := JSONPathEdit new
		        replace: '$..title' using: [ :node | node value size ];
		        remove: '$..book[?@.tags]';
		        yourself.
	self readers do: [ :reader | self should: [ edit applyTo: (reader value: self json) ] raise: JSONPathEditConflict ].
	edit := JSONPathEdit new
		        replace: '$..title' using: [ :node | node value size ];
		        remove: '$..["isbn", "", "tags"]';
		        yourself.
	self readers do: [ :reader |
			| json plan |
			json := reader value: self json.
			plan := edit planFor: json.
			self assert: (STONJSON fromString: (NeoJSONWriter toString: plan result)) equals: (STONJSON fromString: '{"store": {"book": [
				{"title": 4, "price": 8}, {"title": 7, "price": 12.5}, {"title": 7, "price": 1e1, "sold": true}]}}').
			self
				assertCollection: (plan jsonPatch collect: [ :each | each at: 'path' ])
				hasSameElements:
				#( '/store/book/2/title' '/store/book/2/' '/store/book/1/title' '/store/book/1/isbn' '/store/book/0/title'
				   '/store/book/0/tags' ).
			self assert: json equals: (reader value: self json) ]
]

{ #category : 'tests' }
JSONPathLibrariesTest >> testSameMatches [

	{
		('$.store.book[0].title' -> #( '$[''store''][''book''][0][''title'']' )).
		('$..title'
		 -> #( '$[''store''][''book''][0][''title'']' '$[''store''][''book''][1][''title'']' '$[''store''][''book''][2][''title'']' )).
		('$..book[?@.price <= 10].price' -> #( '$[''store''][''book''][0][''price'']' '$[''store''][''book''][2][''price'']' )).
		('$..book[?@.isbn == null]' -> #( '$[''store''][''book''][1]' )).
		('$..book[?@.sold == true]' -> #( '$[''store''][''book''][2]' )).
		('$..book[?@.title == "Émile 𝄞"]' -> #( '$[''store''][''book''][1]' )).
		('$..book[?length(@.title) == 7]' -> #( '$[''store''][''book''][1]' '$[''store''][''book''][2]' )).
		('$..book[?match(@.title, "\\p{Lu}\\p{Ll}+")]' -> #( '$[''store''][''book''][0]' '$[''store''][''book''][2]' )).
		('$..book[?@.tags == $.store.book[0].tags]' -> #( '$[''store''][''book''][0]' )).
		('$..[""]["a.b"]' -> #( '$[''store''][''book''][2][''''][''a.b'']' )).
		('$.missing' -> #(  )) } do: [ :expected |
			| path |
			path := expected key asJSONPath.
			self readers do: [ :reader | self assert: (path pathsIn: (reader value: self json)) equals: expected value ] ]
]

{ #category : 'tests' }
JSONPathLibrariesTest >> testSameObjects [
	"An object is equal to the same one from another reader, whatever their classes are."

	| objects |
	objects := self readers collect: [ :reader | reader value: self json ].
	objects doWithIndex: [ :object :index |
		self assert: (('$[?@ == $[{1}]]' format: { (index - 1) }) asJSONPath nodesIn: objects) size equals: objects size ]
]
