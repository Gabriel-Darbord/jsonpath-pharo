"
I load JSONPath and its tests. Neither depends on another project.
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
			spec package: 'JSONPath'.
			spec package: 'JSONPath-Tests' with: [ spec requires: #( 'JSONPath' ) ].
			spec group: 'Core' with: #( 'JSONPath' ).
			spec group: 'Tests' with: #( 'JSONPath-Tests' ).
			spec group: 'default' with: #( 'Core' 'Tests' ) ]
]
