extends Node
class_name BattleEnemyAiManager

@export var turnManager: TurnCalculator
@export var movementManager: MovementManager
@export var mapManager: MapManager
@export var teamsManager: BattleTeamsManager
@export var attackManager: BattleAttackManager
@export var stateManager: State_Factory_Battle

var availableMinions: Array[Ludzik]
var current_minion: Ludzik
var current_action: Dictionary

signal actionSelected

func _ready() -> void:
	#Nowa akcja state podpiąć itd
	var start_enemy_turn = stateManager.get_state("Bstate_start_enemy_turn")
	if start_enemy_turn:
		start_enemy_turn.arrangeTeam.connect(startNewTurn)
	
	var enemy_choose_minion = stateManager.get_state("Bstate_enemy_choose_minion")
	if enemy_choose_minion:
		enemy_choose_minion.StartCalculation.connect(getAction)
		actionSelected.connect(enemy_choose_minion.MinionSelected)
	
	if stateManager.get_state("Bstate_enemy_take_action"):
		stateManager.get_state("Bstate_enemy_take_action").performAction.connect(useAction)

func getAction():
	if availableMinions.is_empty():
		var current_state = stateManager.current_state
		if current_state is Bstate_enemy_choose_minion:
			current_state.Transitioned.emit(current_state, "Bstate_enemy_end_turn")
		return

	var minion = pullRandomMinion()
	print("Calling for " + minion.name)
	var bestAction = turnManager.calculate_enemy_moves(minion)
	
	current_minion = minion
	current_action = bestAction
	
	actionSelected.emit()

func useAction():
	await PerformAction(current_minion, current_action)
	if availableMinions.size() > 0:
		if stateManager.current_state is Bstate_enemy_take_action:
			stateManager.current_state.NextStep(false)
	elif stateManager.current_state is Bstate_enemy_take_action:
		stateManager.current_state.NextStep(true)

func startNewTurn(new_minions: Array):
	availableMinions.clear()
	availableMinions.append_array(new_minions)
		
func pullRandomMinion()->Ludzik:
	var minion = availableMinions.pop_at(randi() % availableMinions.size())
	return minion

func chooseAction(actions: Array):
	#Tu później dodać by brał top10/top20 i względem X wybrał najlepszy :>
	pass

"""
{"new_position": tile, "action": "attack", "weapon": weapon, "target": target} Attack
{"new_position": tile, "action": "use_item", "item": item, "target": target} Item
{"action": "wait"} Wait
"""
func PerformAction(minion: Ludzik, action: Dictionary):
	#DEBUG
	if action.has("new_position"):
		print_debug("Start",minion.name," action ", action["action"]," to ",action["new_position"]," againts ", action["target"])
	
	#1. Wykonać ruch
	if action.has("new_position"):
		if minion.grid_position != action["new_position"]:
			await MoveAction(minion, action["new_position"])
	
	#2 Wykonać atak/użyć itemu
	match action["action"]:
		"attack":
			minion.stats.weapon_stats = action['weapon']
			attackManager.perform_attack(minion, action["weapon"], action["target"])
		"use_item":
			print("TODO USE ITEM")
		"wait":
			print("No good move, waiting ",minion)
	#3. Wykonać obliczenia itd
	
	#TODO 4. Odpalić ekranik z walką (Ale to później) 
	

func MoveAction(minion: Ludzik, new_position: Vector2):
	var path = mapManager.astargrid.get_point_path(minion.grid_position, new_position)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	for point in path:
		print("Moving to ", point)
		tween.tween_property(minion, "global_position", point, 0.5)
	await tween.finished
	
	#To będzie git na później jak dodam animację :)
	if path.size() > 0:
		minion.update_grid_position(mapManager.calculate_grid_position(mapManager.main_tilemap, path.get(path.size()-1)))
	
