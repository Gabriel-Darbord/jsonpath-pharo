"
I load JSONPath, which depends on no other project:

- `Core`, which is also `default`: the library.
- `Tests`: the library, its tests and its benchmarks. The tests evaluate expressions on what NeoJSON reads, so this group loads NeoJSON too, at a fixed version.
"
Class {
	#name : 'BaselineOfJSONPath',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfJSONPath',
	#package : 'BaselineOfJSONPath'
}

{ #category : 'baselines' }
BaselineOfJSONPath >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec baseline: 'NeoJSON' with: [
					spec
						repository: 'github://svenvc/NeoJSON:v18/repository';
						loads: #( 'core' ) ].
			spec package: 'JSONPath'.
			spec package: 'JSONPath-Tests' with: [ spec requires: #( 'JSONPath' 'NeoJSON' ) ].
			spec group: 'Core' with: #( 'JSONPath' ).
			spec group: 'Tests' with: #( 'JSONPath-Tests' ).
			spec group: 'default' with: #( 'Core' ) ]
]
