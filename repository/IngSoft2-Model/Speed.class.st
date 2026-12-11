Class {
	#name : 'Speed',
	#superclass : 'Card',
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'accessing' }
Speed >> affectsMovement [

	^ 1
]

{ #category : 'accessing' }
Speed >> applyTo: aGame from: aShip applyTo: aTarget [

	aGame addPermanentEffect: self to: aTarget
]
