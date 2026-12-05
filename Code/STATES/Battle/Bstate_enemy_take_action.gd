extends battle_state
class_name Bstate_enemy_take_action

signal performAction

func Enter():
	performAction.emit()
	
func NextStep(end: bool = false):
	if end:
		print("End of enemy minions")
		Transitioned.emit(self, "Bstate_enemy_end_turn")
		return
	Transitioned.emit(self, "Bstate_enemy_end_action")
