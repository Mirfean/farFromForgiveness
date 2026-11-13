extends battle_state
class_name Bstate_enemy_choose_minion

signal StartCalculation

func Enter():
	StartCalculation.emit()

func MinionChoosed():
	Transitioned.emit(self, "Bstate_enemy_action")
 
