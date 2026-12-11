Class {
	#name : 'Acceleration',
	#superclass : 'Card',
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'accessing' }
Acceleration >> affectsMovement [

	^ 1
]

{ #category : 'accessing' }
Acceleration >> applyTo: aGame from: aShip applyTo: aTarget [

	aGame addPermanentEffect: self to: 0
]

{ #category : 'accessing' }
Acceleration >> targetIndexBasedOn: aTargetIndex [

	^ 0
]
