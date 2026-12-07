extends battle_state
class_name Bstate_player_end_turn

signal end_player_turn

var battleResultManager: BattleResultManager 

func Enter():
	print_debug("End player turn")
	if not battleResultManager:
		battleResultManager = get_tree().get_first_node_in_group("BattleReqs")
	if battleResultManager.checkAllRequirements():
		Transitioned.emit(self, "Bstate_end_battle")
		return
	end_player_turn.emit()
	Transitioned.emit(self, "Bstate_start_enemy_turn")

func Exit():
	pass
