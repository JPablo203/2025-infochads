Class {
	#name : 'Effect',
	#superclass : 'Object',
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'accessing' }
Effect >> applyToAllSpaceShips: aPosition [

	^ Position at: aPosition withLaps: 0
]

{ #category : 'accessing' }
Effect >> applyToSpaceShip: aPosition [

	^ Position at: aPosition withLaps: 0
]

{ #category : 'accessing' }
Effect >> damageAllShields [

	^ false
]

{ #category : 'accessing' }
Effect >> damageShield [

	^ false
]

{ #category : 'accessing' }
Effect >> giveCardToShip: aSpaceShip [

	"Los efectos no otorgan cartas"
]

{ #category : 'testing' }
Effect >> isGlobal [

	^ false
]

{ #category : 'testing' }
Effect >> isWormHole [

	^ false
]
