extends battle_state
class_name Bstate_start_enemy_turn

func Enter():
	print("Elo żelo")

func InputState(_event: InputEvent):
	if _event.is_action_pressed("confirm"):
		start_turn()

func start_turn():
	Transitioned.emit(self, "Bstate_enemy_choose_minion")
