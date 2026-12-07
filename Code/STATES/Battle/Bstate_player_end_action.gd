extends battle_state
class_name Bstate_player_end_action

signal action_performed

var battleReqs: BattleResultManager
var selectionModule: selection_module

func _ready() -> void:
	if not battleReqs:
		battleReqs = get_tree().get_first_node_in_group("BattleReqs")

func Enter():
	#TODO remove current minion info for next one and check if we lost or win
	#All other things should be handled in previous states
	print_debug("player end action")
	action_performed.emit()
	if battleReqs.checkAllRequirements():
		Transitioned.emit(self, "Bstate_end_battle")
		return
	
	if len(selectionModule.selection_minions) > 0:
		print("More minions to fight!")
		restart_action_loop()
	else:
		go_to_end_round()

func restart_action_loop():	
	Transitioned.emit(self, "Bstate_player_choose_minion")

func go_to_end_round():
	Transitioned.emit(self, "Bstate_player_end_turn")

func Exit():
	pass
