extends battle_state
class_name Bstate_start_enemy_turn

@export var teamsManager: BattleTeamsManager

signal arrangeTeam

func Enter():
	if not teamsManager:
		teamsManager = get_tree().get_first_node_in_group("BattleTeamsManager")

func InputState(_event: InputEvent):
	if _event.is_action_pressed("confirm"):
		start_turn()

func start_turn():
	print("Elo żelo ", arrangeTeam.get_connections())
	arrangeTeam.emit(teamsManager.EnemyTeam)
	Transitioned.emit(self, "Bstate_enemy_choose_minion")
