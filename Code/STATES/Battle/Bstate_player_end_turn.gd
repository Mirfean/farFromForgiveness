extends battle_state
class_name Bstate_player_end_turn

signal end_player_turn

func Enter():
	print_debug("End player turn")
	end_player_turn.emit()
	Transitioned.emit(self, "Bstate_start_enemy_turn")

func Exit():
	pass
