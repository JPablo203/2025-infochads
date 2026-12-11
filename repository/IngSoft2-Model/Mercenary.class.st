Class {
	#name : 'Mercenary',
	#superclass : 'Card',
	#instVars : [
		'ally'
	],
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'accessing' }
Mercenary >> applyTo: aGame from: aShip applyTo: aTarget [

	aGame addPermanentEffect: self to: aTarget
]

{ #category : 'accessing' }
Mercenary >> getAlly [

	^ ally
]

{ #category : 'testing' }
Mercenary >> hasNoMercenary [

	^ ally isNil
]

{ #category : 'testing' }
Mercenary >> isMercenary [

	^ true
]

{ #category : 'accessing' }
Mercenary >> modifyThrow: aTotalThrow using: aDiceSet [

	^ aTotalThrow + aDiceSet toss
]

{ #category : 'accessing' }
Mercenary >> signContract: aMercenarySpaceShip [

	ally := aMercenarySpaceShip
]
