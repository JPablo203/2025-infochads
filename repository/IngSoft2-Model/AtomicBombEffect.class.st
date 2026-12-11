Class {
	#name : 'AtomicBombEffect',
	#superclass : 'Effect',
	#instVars : [
		'desplacement'
	],
	#classInstVars : [
		'shieldScrificed'
	],
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'as yet unclassified' }
AtomicBombEffect class >> mustBeCero: aDesplacement [

	(aDesplacement isInteger not or: [ aDesplacement ~= 0 ]) ifTrue: [
		Error signal: 'The desplacement must be 0.' ]
]

{ #category : 'as yet unclassified' }
AtomicBombEffect class >> with: aDesplacement [

	self mustBeCero: aDesplacement.
	^ self new initializedWith: aDesplacement
]

{ #category : 'accessing' }
AtomicBombEffect >> applyToAllSpaceShips: aPosition [

	^ Position at: 0 withLaps: 0
]

{ #category : 'accessing' }
AtomicBombEffect >> applyToSpaceShip: aPosition [

	^ Position at: 0 withLaps: 0
]

{ #category : 'accessing' }
AtomicBombEffect >> damageAllShields [

	^ true
]

{ #category : 'accessing' }
AtomicBombEffect >> initializedWith: aDesplacement [

	desplacement := aDesplacement
]

{ #category : 'testing' }
AtomicBombEffect >> isGlobal [

	^ true
]
