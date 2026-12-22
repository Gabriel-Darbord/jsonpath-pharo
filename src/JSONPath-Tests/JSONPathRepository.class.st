"
I find the files of the repository that are not code: the compliance suite and the Unicode data.
"
Class {
	#name : 'JSONPathRepository',
	#superclass : 'Object',
	#category : 'JSONPath-Tests-Resources',
	#package : 'JSONPath-Tests',
	#tag : 'Resources'
}

{ #category : 'accessing' }
JSONPathRepository class >> directory [
	"Loading keeps no file of the repository but the packages, so I look for the directory they come from: the clone when Iceberg has one, else the directory that Metacello loaded."

	| registration description |
	(IceRepository registeredRepositoryIncludingPackage: self package) ifNotNil: [ :repository |
		repository location ifNotNil: [ :directory | ^ directory ] ].
	registration := MetacelloProjectRegistration
		                registrationForClassNamed: 'BaselineOfJSONPath'
		                ifAbsent: [ ^ self error: 'JSONPath was not loaded with its baseline: where is its repository?' ].
	description := registration repositoryDescriptions first.
	(#( 'tonel' 'filetree' ) includes: (description copyUpTo: $:)) ifFalse: [ ^ self error: 'No directory in ' , description ].
	^ ((description copyAfter: $:) withoutPrefix: '//') asFileReference parent
]

{ #category : 'accessing' }
JSONPathRepository class >> fileAt: aPath [
	"The path is an Array of names, from the directory of the repository."

	| file |
	file := aPath inject: self directory into: [ :parent :each | parent / each ].
	file exists ifFalse: [ ^ self error: 'There is no file ' , file fullName ].
	^ file
]
