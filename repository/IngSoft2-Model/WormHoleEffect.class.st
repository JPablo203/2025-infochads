Class {
	#name : 'WormHoleEffect',
	#superclass : 'Effect',
	#instVars : [
		'destination'
	],
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'instance creation' }
WormHoleEffect class >> with: aDestination [

	^ self new initializeWith: aDestination
]

{ #category : 'as yet unclassified' }
WormHoleEffect >> applyToSpaceShip: aPosition [

	^ Position at: destination withLaps: 0
]

{ #category : 'initialization' }
WormHoleEffect >> initializeWith: aDestination [

	destination := aDestination
]

{ #category : 'testing' }
WormHoleEffect >> isWormHole [

	^ true
]
