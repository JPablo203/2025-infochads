Class {
	#name : 'Cancellation',
	#superclass : 'Card',
	#instVars : [
		'removedEffect'
	],
	#category : 'IngSoft2-Model',
	#package : 'IngSoft2-Model'
}

{ #category : 'accessing' }
Cancellation >> applyTo: aGame from: aShip applyTo: aTarget [

	aGame removePermanentEffect: removedEffect from: aTarget
]

{ #category : 'accessing' }
Cancellation >> effectTypeToCancel: effectToRemove [

	removedEffect := effectToRemove
]

{ #category : 'accessing' }
Cancellation >> getEffect [

	^ removedEffect
]
