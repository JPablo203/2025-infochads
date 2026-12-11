Class {
	#name : 'Cell',
	#superclass : 'Object',
	#instVars : [
		'effect'
	],
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'testing' }
Cell class >> has: effect [

	^ self new initializeWithA: effect 
]

{ #category : 'accessing' }
Cell >> affectOnly: aSpaceShip thatIsPlacedIn: spaceShipPositions [

	spaceShipPositions
		at: aSpaceShip id
		put: ((spaceShipPositions at: aSpaceShip id) replacePositionWith:
				 (effect applyToSpaceShip:
					  (spaceShipPositions at: aSpaceShip id) position))
]

{ #category : 'accessing' }
Cell >> affectTheShieldOf: aSpaceShip [

	effect damageShield ifTrue: [ aSpaceShip loseShield ]
]

{ #category : 'accessing' }
Cell >> affectTheShieldOfAll: spaceShips [

	effect damageAllShields ifTrue: [
		spaceShips do: [ :ship | ship loseShield ] ]
]

{ #category : 'accessing' }
Cell >> dontAffect: aSpaceShip butInstedAffectAll: spaceShips thatArePlacedIn: spaceShipPositions [

	spaceShips do: [ :ship |
		ship == aSpaceShip ifFalse: [
			spaceShipPositions
				at: ship id
				put: ((spaceShipPositions at: ship id) replacePositionWith:
						 (effect applyToAllSpaceShips:
							  (spaceShipPositions at: ship id) position)) ] ]
]

{ #category : 'accessing' }
Cell >> effect [

	^ effect 
]

{ #category : 'accessing' }
Cell >> giveCardToShip: aSpaceShip [

	effect giveCardToShip: aSpaceShip
]

{ #category : 'initialization' }
Cell >> initializeWithA: anEffect [

	effect := anEffect
]

{ #category : 'testing' }
Cell >> isWormHole [

	^ effect isWormHole
]

{ #category : 'converting' }
Cell >> reversed [

	^ CellReversed wrapping: self
]

{ #category : 'accessing' }
Cell >> takeActionOver: aSpaceShip or: spaceShips thatArePlaced: spaceShipPositions [

	self affectOnly: aSpaceShip thatIsPlacedIn: spaceShipPositions. "BH,HP,HSP"
	self giveCardToShip: aSpaceShip. "CG"
	self
		dontAffect: aSpaceShip
		butInstedAffectAll: spaceShips
		thatArePlacedIn: spaceShipPositions.
	"AtmB,"

	self affectTheShieldOf: aSpaceShip.

	self affectTheShieldOfAll: spaceShips
]

{ #category : 'accessing' }
Cell >> takeWormHoleActionOver: aSpaceShip or: spaceShips thatArePlaced: spaceShipPositions [

	effect isWormHole ifTrue: [
		self
			takeActionOver: aSpaceShip
			or: spaceShips
			thatArePlaced: spaceShipPositions ]
]
