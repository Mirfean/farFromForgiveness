extends battle_state
class_name Bstate_enemy_end_action

@export var battleReqs: BattleResultManager

func _ready() -> void:
	if not battleReqs:
		battleReqs = get_tree().get_first_node_in_group("BattleReqs")

func Enter():
	battleReqs.checkAllRequirements()
	Transitioned.emit(self, "Bstate_enemy_choose_minion")
