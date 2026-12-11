Class {
	#name : 'SpecialCards_V2Tests',
	#superclass : 'TestCase',
	#category : 'IngSoft2-Tests',
	#package : 'IngSoft2-Tests'
}

{ #category : 'asserting' }
SpecialCards_V2Tests >> should: anErrorBlock raise: anErrorClass withMessageText: anErrorMessage [

	self
		should: anErrorBlock
		raise: anErrorClass
		withExceptionDo: [ :error |
		self assert: error messageText equals: anErrorMessage ]
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testDoubleReversalOnAccelerationRestoresOriginalBonus [

	| aGame aDiceSet aBoard accelerationCard reversal1 reversal2 |
	"Acceleration (+1 a todos) revertido dos veces vuelve a sumar +1.
	 Turno 1 (Nave 1): 1 + (2 + 1) = 4.
	 Turno 2 (Nave 2): 1 + (9 + 1) = 11 -> completa la vuelta y gana."
	aDiceSet := RiggedDice new initializeWith: { 2. 9 }.
	aBoard := Board
		          withSize: 10
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	accelerationCard := Acceleration new.
	reversal1 := Reversal reversing: accelerationCard.
	reversal2 := Reversal reversing: accelerationCard.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         accelerationCard.
				         reversal2.
				         reversal1 }.

	aGame useCard: accelerationCard from: 1 applyTo: 0.
	aGame useCard: reversal1 from: 2 applyTo: 0.
	aGame useCard: reversal2 from: 1 applyTo: 0.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 4.
	self assert: (aGame positionOf: 2) equals: 10.
	self assert: (aGame isOver).
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testDoubleReversePolarityOnSameCellRestoresNormalBehavior [

	| aGame aDiceSet aBoard reversePolarity1 reversePolarity2 aConfigureDiceSet reversePolarity3 |
	"Casillero 4 tiene BlackHole (-4). Se aplica ReversePolarity dos veces sobre 4 -> vuelve a afectar a Nave 1.
	 Turno 1 (Nave 1): 1 + 3 = 4 -> BlackHole (-4) -> vuelve a 1.
	 Turno 2 (Nave 2): 1 + 10 = 11 -> pasa la meta en tablero de 10 y gana."
	aDiceSet := RiggedDice new initializeWith: { 3. 10 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 100. 0. 0. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	reversePolarity1 := ReversePolarity new.
	reversePolarity2 := ReversePolarity new.
	reversePolarity3 := ReversePolarity new.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         reversePolarity1.
				         reversePolarity3.
				         reversePolarity2 }.

	aGame useCard: reversePolarity1 from: 1 applyTo: 4.
	aGame useCard: reversePolarity2 from: 2 applyTo: 4.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 1.
	self assert: (aGame positionOf: 2) equals: 7
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testRedoAfterReversalRepeatsReversalEffect [

	| aGame aDiceSet aBoard speed1 dummyCard reversalCard redoCard |
	"Reparto en bloque: Nave 1 recibe { speed1. carta random } y Nave 2 recibe { reversalCard. redoCard }.
	 Nave 1 juega speed1 sobre sí misma. Nave 2 revierte speed1 y luego usa Redo sobre Nave 1 (restaurando +1).
	 Turno 1 (Nave 1): 1 + (4 + 1) = 6.
	 Turno 2 (Nave 2): 1 + 10 = 11 -> completa la vuelta."
	aDiceSet := RiggedDice new initializeWith: { 4. 10 }.
	aBoard := Board
		          withSize: 10
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	speed1 := Speed new.
	dummyCard := Speed new.
	reversalCard := Reversal reversing: speed1.
	redoCard := Redo new.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 2
		         withDeck: {
				         speed1.
				         Speed new.
				         reversalCard.
				         redoCard }.

	aGame useCard: speed1 from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo: 1.
	aGame useCard: redoCard from: 2 applyTo: 1.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 6.
	self assert: (aGame positionOf: 2) equals: 1
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testRedoAfterReversePolarityRepeatsReversePolarityOnAnotherCell [

	| aGame aDiceSet aBoard reversePolarityCard redoCard aConfigureDiceSet |
	"Casilleros 4 y 5 tienen BlackHole (-4). Nave 1 invierte el 4 con ReversePolarity y el 5 con Redo.
	 Turno 1 (Nave 1): 1 + 3 = 4 (invertido -> Nave 1 queda en 4, Nave 2 recibe -4 y queda en 1).
	 Turno 2 (Nave 2): 1 + 4 = 5 (invertido -> Nave 2 queda en 5, Nave 1 recibe -4 y vuelve a 1).
	 Turno 3 (Nave 1): 1 + 10 = 11 -> completa la vuelta"
	aDiceSet := RiggedDice new initializeWith: { 3. 4. 10 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 100. 0. 0. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 10
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet .
	reversePolarityCard := ReversePolarity new.
	redoCard := Redo new.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 2
		         withDeck: {
				         reversePolarityCard.
				         redoCard }.

	aGame useCard: reversePolarityCard from: 1 applyTo: 4.
	aGame useCard: redoCard from: 1 applyTo: 5.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 1.
	self assert: (aGame positionOf: 2) equals: 5
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testReversePolarityOnWormHoleEntryAffectsOtherShipsAndLeavesExitNormal [

	| aGame aDiceSet aBoard reversePolarityCard |
	"WormHole entre 3 y 10. Nave 1 cae en 3 (invertido): Nave 1 se queda en 3 y Nave 2 es teletransportada a 10.
	 Luego Nave 2 cae en 3 en su turno? No, Nave 2 queda en 10. Probamos además que la salida en 10 siga normal."
	aDiceSet := RiggedDice new initializeWith: { 2. 1.}.
	aBoard := Board
		          withSize: 20
		          composedOf: (WormHole startingAt: 3 endingAt: 10)
		          andACellConfiguration: {  }.
	reversePolarityCard := ReversePolarity new.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 2
		         withDeck: { reversePolarityCard }.

	aGame useCard: reversePolarityCard from: 1 applyTo: 3.
	aGame start.

	"Turno 1 (Nave 1): 1 + 2 = 3 (WormHole invertido -> Nave 1 queda en 3, Nave 2 va a 10)"
	"Turno 2 (Nave 2): 10 + 1 = 11"
	self assert: (aGame positionOf: 1) equals: 3.
	self assert: (aGame positionOf: 2) equals: 11
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedButNoPermanentCardHasBeenUsed [

	| aGame aDiceSet aBoard speedCard reversalCard |
	aDiceSet := RiggedDice new initializeWith: { 2 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	speedCard := Speed new.
	reversalCard := Reversal reversing: speedCard. "Antes de activar el juego pregunta que efecto de los permanentes disponibles quiere revertir (Siempre una instancia de este Efecto)"
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         speedCard.
				         speedCard.
				         reversalCard }.

	self
		should: [ aGame useCard: reversalCard from: 2 applyTo: 1 ]
		raise: Error
		withMessageText:
		'Cannot use Reversal: The targeted permanent effect is not active on the selected Ship/s.'
	
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToASpeedCardThenCancellationIsAppliedToThatReversedCardButThereIsTwoOfTheSameCardOneReversedAndOneNormal [

	| aGame aDiceSet aBoard speedCard reversalCard cancellationCard |
	aDiceSet := RiggedDice new initializeWith: { 2 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	speedCard := Speed new.
	reversalCard := Reversal reversing: speedCard.
	cancellationCard := Cancellation new.
	cancellationCard effectTypeToCancel: speedCard.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         speedCard.
				         cancellationCard.
				         reversalCard }.

	aGame useCard: speedCard from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo: 1.
	aGame useCard: cancellationCard from: 1 applyTo: 1.

	aGame start.

	self assert: (aGame positionOf: 1) equals: 3
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToASpeedCardThenCancellationIsAppliedToThatReversedCardThenShipMovesNormal [

	| aGame aDiceSet aBoard speedCard reversalCard cancellationCard speedCard2 |
	aDiceSet := RiggedDice new initializeWith: { 2 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	speedCard := Speed new.
	speedCard2 := Speed new.
	"Creo 2 Speed para que sean distintos en memoria talque al momento de querer revertir y cancelar el que tiene el efecto revertido pueda ser eliminado y no el que tiene efecto normal"
	reversalCard := Reversal reversing: speedCard2.
	cancellationCard := Cancellation new.
	cancellationCard effectTypeToCancel: reversalCard.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         speedCard.
				         speedCard2.
				         reversalCard.
				         Acceleration new.
				         cancellationCard }.

	aGame useCard: speedCard from: 1 applyTo: 1.
	aGame useCard: speedCard2 from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo: 1.
	aGame drawCardFor: 1.
	aGame useCard: cancellationCard from: 1 applyTo: 1.

	aGame start.

	self assert: (aGame positionOf: 1) equals: 4
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToAccelerationCardAffectedByReversalThenShipsMovesWithAccelerationIncrement [

	| aGame aDiceSet aBoard reversalCard accelerationCard |
	aDiceSet := RiggedDice new initializeWith: { 2. 5 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	accelerationCard := Acceleration new.
	reversalCard := Reversal reversing: accelerationCard.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         accelerationCard.
				         reversalCard .
				         reversalCard }.

	aGame useCard: accelerationCard from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo: 1.
	aGame useCard: reversalCard from: 1 applyTo: 1.

	aGame start.

	self assert: (aGame positionOf: 1) equals: 4.
	self assert: (aGame positionOf: 2) equals: 7.
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToAccelerationCardThenShipsGoesoneCellLessThanExpected [

	| aGame aDiceSet aBoard reversalCard accelerationCard |
	aDiceSet := RiggedDice new initializeWith: { 2. 5 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	accelerationCard := Acceleration new.
	reversalCard := Reversal reversing: accelerationCard.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         accelerationCard.
				         accelerationCard.
				         reversalCard }.

	aGame useCard: accelerationCard from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo: 1.

	aGame start.

	self assert: (aGame positionOf: 1) equals: 2.
	self assert: (aGame positionOf: 2) equals: 5
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToMercenaryCardDuringCombatMercenaryReducesTotalThrowThusMakingShip1Lose [

	| aGame aDiceSet aBoard reversalCard mercenaryCard |
	aDiceSet := RiggedDice new initializeWith: { 5. 5. 5. 2. 4 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	mercenaryCard := Mercenary new.
	reversalCard := Reversal reversing: mercenaryCard.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         mercenaryCard.Speed.
				         reversalCard }.

	aGame useCard: mercenaryCard from: 1 applyTo: 1.
	aGame chooseMercenary: 3 for: 1.
	aGame useCard: reversalCard from: 2 applyTo: 1.

	aGame start.
	"La forma en que reversal funciona sobre mercenary es el reducir el totalThrow en vez de aumentar. Considero que para esta carta al aplicarla la nave mercenaria es hipontizada para perjudicar al empleado para que pierda. Al estar hipnotizado y estar ligados por el contrato ambos pierden escudo en el caso de que pierdan el combate. (Enunciado solo dice que ayuda al contrincante, no que no se ve afectada por su funcion original al momento de aplicar la carta )"
	
	self assert: (aGame shieldOf: 1) equals:2.
	self assert: (aGame shieldOf: 3) equals:2.	

]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToMercenaryCardForTwoShipsDuringCombatMercenariesReducesTotalThrowThusMakingShip1Lose [

	| aGame aDiceSet aBoard reversalCard mercenaryCard mercenaryCard1 reversalCard1 |
	aDiceSet := RiggedDice new initializeWith: { 5. 5. 3. 4. 4. 1}.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	mercenaryCard := Mercenary new.
	mercenaryCard1 := Mercenary new.
	reversalCard := Reversal reversing: mercenaryCard.
	reversalCard1 := Reversal reversing: mercenaryCard1.
	aGame := Game
		         playedIn: aBoard
		         by: 4
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         mercenaryCard.reversalCard1 .
				         reversalCard. mercenaryCard1 }.

	aGame useCard: mercenaryCard from: 1 applyTo: 1.
	aGame chooseMercenary: 3 for: 1.
	aGame useCard: mercenaryCard1 from: 2 applyTo: 2.
	aGame chooseMercenary: 4 for: 2.
	aGame useCard: reversalCard from: 2 applyTo: 1.
	aGame useCard: reversalCard1 from: 1 applyTo: 2.

	aGame start.
	"La forma en que reversal funciona sobre mercenary es el reducir el totalThrow en vez de aumentar. Considero que para esta carta al aplicarla la nave mercenaria es hipontizada para perjudicar al empleado para que pierda. Al estar hipnotizado y estar ligados por el contrato ambos pierden escudo en el caso de que pierdan el combate. (Enunciado solo dice que ayuda al contrincante, no que no se ve afectada por su funcion original al momento de aplicar la carta )"
	
	self assert: (aGame shieldOf: 1) equals:2.
	self assert: (aGame shieldOf: 3) equals:2.	

]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToSpeedCardAffectedByReversalThenShipMovesWithSpeedIncrement [

	| aGame aDiceSet aBoard speedCard reversalCard |
	aDiceSet := RiggedDice new initializeWith: { 2 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	speedCard := Speed new.
	reversalCard := Reversal reversing: speedCard.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { speedCard. reversalCard .reversalCard }.

	aGame useCard: speedCard from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo:1.
	aGame useCard: reversalCard from: 1 applyTo:1.	
	
	aGame start.

	self assert: (aGame positionOf: 1) equals: 4
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToSpeedCardThenRedoIsAppliedAndShipMovesWithSpeedBonus [

	| aGame aDiceSet aBoard speedCard reversalCard redoCard |
	aDiceSet := RiggedDice new initializeWith: { 2 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	speedCard := Speed new.
	reversalCard := Reversal reversing: speedCard.
	redoCard := Redo new.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { speedCard. redoCard .reversalCard }.

	aGame useCard: speedCard from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo:1.
	aGame useCard: redoCard from: 1 applyTo: 1.
	
	aGame start.

	self assert: (aGame positionOf: 1) equals: 4
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversalCardIsAppliedToSpeedCardThenShipGoesoneCellLessThanExpected [

	| aGame aDiceSet aBoard speedCard reversalCard |
	aDiceSet := RiggedDice new initializeWith: { 2 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: {  }.
	speedCard := Speed new.
	reversalCard := Reversal reversing: speedCard.
	aGame := Game
		         playedIn: aBoard
		         by: 2
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         speedCard.
				         speedCard.
				         reversalCard }.

	aGame useCard: speedCard from: 1 applyTo: 1.
	aGame useCard: reversalCard from: 2 applyTo: 1.

	aGame start.

	self assert: (aGame positionOf: 1) equals: 2
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReverseCardDobleAppliedOnTheSameCellThenEffectIsTheOrginalAndNotReversedEffectAtomicBombCell [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 4 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 0. 100. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         ReversePolarity new.
				         ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 5. "En el apply el num representa el numero de casillero"
	aGame useCard: ReversePolarity new from: 1 applyTo: 5.
	aGame start.

	self assert: (aGame shieldOf: 1) equals: 2.
	self assert: (aGame shieldOf: 2) equals: 2.
	self assert: (aGame shieldOf: 3) equals: 2.
	self assert: (aGame positionOf: 1) equals: 1.
	self assert: (aGame positionOf: 2) equals: 1.
	self assert: (aGame positionOf: 3) equals: 1
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReverseCardDobleAppliedOnTheSameCellThenEffectIsTheOrginalAndNotReversedEffectBlackHole [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 10 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 100. 0. 0. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         ReversePolarity new.
				         ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 10. "En el apply el num representa el numero de casillero"
	aGame useCard: ReversePolarity new from: 1 applyTo: 10.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 7.
	self assert: (aGame positionOf: 2) equals: 1.
	self assert: (aGame positionOf: 3) equals: 1
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReverseCardDobleAppliedOnTheSameCellThenEffectIsTheOrginalAndNotReversedEffectCardGiver [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 10 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 0. 0. 0. 100. 100. 0. 3. 30. 20. 10. 6.
		                     4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new.  ReversePolarity new}.

	aGame useCard: ReversePolarity new from: 1 applyTo: 10. "En el apply el num representa el numero de casillero"
	aGame useCard: ReversePolarity new from: 1 applyTo: 10.
	aGame start.

	self assert: (aGame getCardDeckSizeOf: 1) equals: 1.
	
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReverseCardDobleAppliedOnTheSameCellThenEffectIsTheOrginalAndNotReversedEffectHyperJump [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 10 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 100. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new.  ReversePolarity new}.

	aGame useCard: ReversePolarity new from: 1 applyTo: 11. "En el apply el num representa el numero de casillero"
	aGame useCard: ReversePolarity new from: 1 applyTo: 11.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 41.	
	self assert: (aGame positionOf: 2) equals:1.
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReverseCardDobleAppliedOnTheSameCellThenEffectIsTheOrginalAndNotReversedEffectHyperSpaceJump [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 10 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 100. 0. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         ReversePolarity new.
				         ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 11. "En el apply el num representa el numero de casillero"
	aGame useCard: ReversePolarity new from: 1 applyTo: 11.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 15.
	self assert: (aGame shieldOf: 1) equals: 2.
	self assert: (aGame positionOf: 2) equals: 1.
	self assert: (aGame shieldOf: 2) equals: 3.
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReverseCardDobleAppliedOnTheSameCellThenEffectIsTheOrginalAndNotReversedEffectMoonWalk [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 10. 11. 5}.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 0. 0. 100. 0. 100. 0. 3. 30. 20. 10.
		                     4. 4. 4. 4. 4. 0 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: {
				         ReversePolarity new.
				         ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 6. "En el apply el num representa el numero de casillero"
	aGame useCard: ReversePolarity new from: 1 applyTo: 6.
	aGame start.

	self assert: (aGame positionOf: 1) equals: 3.
	self assert: (aGame positionOf: 2) equals: 8.
	self assert: (aGame positionOf: 3) equals: 6
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversePolarityCardAppliedToBlackHoleCellAffectsAllOtherShipsExceptTheOneOnTheBlackHoleCell [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 10. 14. 4 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 100. 0. 0. 0. 0. 0. 100. 0. 3. 30. 20. 10. 6.
		                     4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 5. "En el apply el num representa el numero de casillero"
	aGame start.

	self assert: (aGame positionOf: 1) equals: 3.
	self assert: (aGame positionOf: 2) equals: 7.
	self assert: (aGame positionOf: 3) equals: 5.
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversePolarityCardAppliedToHyperSpaceJumpOtherShipsMoveAndLoseShield [
| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 40 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 100. 0. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 41. "En el apply el num representa el numero de casillero"

	aGame start.

	self assert: (aGame positionOf: 1) equals: 41.
	self assert: (aGame positionOf: 2) equals: 5.
	self assert: (aGame positionOf: 3) equals: 5.
	self assert: (aGame shieldOf: 2) equals: 2.
	self assert: (aGame shieldOf: 3) equals: 2.
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversePolarityCardIsAppliedOnACardGiverCellThenSpaceShipDoesntRecieveCard [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 4 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 0. 0. 0. 100. 100. 0. 3. 30. 20. 10. 6.
		                     4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new }.
	
	aGame useCard: ReversePolarity new from: 1 applyTo: 5. "En el apply el num representa el numero de casillero"
	
	aGame start.
	
	self assert: (aGame getCardDeckSizeOf: 1) equals:1. "No recibe Carta dado al efecto inverso"
	self assert: (aGame getCardDeckSizeOf: 2) equals:3.
	self assert: (aGame getCardDeckSizeOf: 3) equals:3.
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversePolarityCardIsAppliedOnAHyperJumpCellThenShipOnReversedCellDoesntMoveWhileOtherMoveWithHyperJump [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 40 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 100. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 41. "En el apply el num representa el numero de casillero"

	aGame start.

	self assert: (aGame positionOf: 1) equals: 41.
	self assert: (aGame positionOf: 2) equals: 31.
	self assert: (aGame positionOf: 3) equals: 21.
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversePolarityCardIsAppliedOnANoEffectCellThenNothingHappens [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 40. 10. 5 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 100. 0. 0. 0. 0. 0. 0. 100. 0. 3. 30. 20. 10.
		                     6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 41. "En el apply el num representa el numero de casillero"

	aGame start.
	
	self assert: (aGame positionOf: 1) equals: 41.
	self assert: (aGame positionOf: 2) equals: 11.
	self assert: (aGame positionOf: 3) equals: 6. 
	self assert: (aGame getCardDeckSizeOf: 1) equals:1.
	self assert: (aGame getCardDeckSizeOf: 2) equals:2.
	"Dejo que la carta se pueda aplicar en una posible Interacion del proyecto las celdas puedan mutar y el jugador quiere plantar el reverse para afectar a los demas o beneficiarse"
	

]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversePolarityCardIsAppliedOnMoonwalkCellThenNoShipsMoveBackWards [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 10. 11. 4 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 0. 0. 100. 0. 100. 0. 3. 30. 20. 10.
		                     4. 4. 4. 4. 4. 0 }.
	aBoard := Board
		          withSize: 100
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new }.

	aGame useCard: ReversePolarity new from: 1 applyTo: 5. "En el apply el num representa el numero de casillero"
	aGame start.

	self assert: (aGame positionOf: 1) equals: 7.
	self assert: (aGame positionOf: 2) equals: 12.
	self assert: (aGame positionOf: 3) equals: 5
]

{ #category : 'tests' }
SpecialCards_V2Tests >> testWhenReversePolarityCardIsApplyToAtomicBombCellThenShiledsNotDamagedShip1IsNotAtBegining [

	| aGame aDiceSet aBoard aConfigureDiceSet |
	aDiceSet := RiggedDice new initializeWith: { 4 }.
	aConfigureDiceSet := RiggedDice new initializeWith:
		                     { 0. 0. 0. 0. 100. 0. 0. 100. 0. 3. 30. 20. 10. 6. 4. 2. 5. 7 }.
	aBoard := Board
		          withSize: 50
		          composedOf: (WormHole startingAt: 1 endingAt: 1)
		          andACellConfiguration: aConfigureDiceSet.
	aGame := Game
		         playedIn: aBoard
		         by: 3
		         throwing: aDiceSet
		         wonAfter: 1
		         withDeck: { ReversePolarity new }.	

	aGame useCard: ReversePolarity new from: 1 applyTo: 5. "En el apply el num representa el numero de casillero"
	aGame start.

	self assert: (aGame shieldOf: 1) equals: 3.
	self assert: (aGame shieldOf: 2) equals: 3.
	self assert: (aGame positionOf: 1) equals:5.
]
