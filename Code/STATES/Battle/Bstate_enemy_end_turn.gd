extends battle_state
class_name Bstate_enemy_end_turn

signal ready_for_next_turn

var battleResultManager: BattleResultManager 

func Enter():
	if not battleResultManager:
		battleResultManager = get_tree().get_first_node_in_group("BattleReqs")
	if battleResultManager.checkAllRequirements():
		Transitioned.emit(self, "Bstate_end_battle")
		return
	WrapUp()
	
func WrapUp():
	print_debug("Cleaning after enemy's turn <-TODO->")
	#TODO Tutaj jakieś animacje, inne pierdoły
	
	ready_for_next_turn.emit()
	EnemyTurnCompleted()

func EnemyTurnCompleted():
	Transitioned.emit(self, "Bstate_start_player_turn")
