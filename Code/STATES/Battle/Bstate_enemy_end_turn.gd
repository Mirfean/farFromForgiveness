extends battle_state
class_name Bstate_enemy_end_turn

signal ready_for_next_turn

func Enter():
	WrapUp()
	
func WrapUp():
	print_debug("Cleaning after enemy's turn <-TODO->")
	#TODO Tutaj jakieś animacje, inne pierdoły
	ready_for_next_turn.emit()
	EnemyTurnCompleted()

func EnemyTurnCompleted():
	Transitioned.emit(self, "Bstate_start_player_turn")
