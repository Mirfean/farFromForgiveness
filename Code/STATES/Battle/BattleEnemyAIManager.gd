extends Node
class_name BattleEnemyAiManager

@export var turnManager: TurnCalculator
@export var movementManager: MovementManager
@export var mapManager: MapManager
@export var teamsManager: BattleTeamsManager
@export var attackManager: BattleAttackManager

var availableMinions: Array[Ludzik]

func startNewTurn(new_minions: Array):
	availableMinions.clear()
	availableMinions.append_array(new_minions)
	
	while(availableMinions.size() > 0):
		var minion = pullRandomMinion()
		print("Calling for " + minion.name)
		var bestAction = turnManager.calculate_early_turn_moves(minion)
		#chooseAction(bestActions)
		PerformAction(minion, bestAction)
	
func pullRandomMinion()->Ludzik:
	var minion = availableMinions.pop_at(randi() % availableMinions.size())
	return minion

func chooseAction(actions: Array):
	#Tu później dodać by brał top10/top20 i względem X wybrał najlepszy :>
	pass

"""
{"new_position": tile, "action": "attack", "weapon": weapon, "target": target} Attack
{"new_position": tile, "action": "use_item", "item": item, "target": target} Item
"""
func PerformAction(minion: Ludzik, action: Dictionary):
	print_debug("Start",minion.name," action ", action["action"]," to ",action["new_position"]," againts ", action["target"])
	
	#1. Wykonać ruch
	if minion.grid_position != action["new_position"]:
		MoveAction(minion, action["new_position"])
	
	#2 Wykonać atak/użyć itemu
	match action["action"]:
		"attack":
			attackManager.perform_attack(minion, action["weapon"], action["target"])
		"use_item":
			print("TODO USE ITEM")
	#3. Wykonać obliczenia itd
	
	#TODO 4. Odpalić ekranik z walką (Ale to później) 


func MoveAction(minion: Ludzik, new_position: Vector2):
	var path = mapManager.astargrid.get_point_path(minion.grid_position, new_position)
	#var tween = create_tween()
	#tween.set_trans(Tween.TRANS_CUBIC)
	#tween.set_ease(Tween.EASE_OUT)
	for point in path:
		print("Moving to ", point)
		#tween.tween_property(minion, "global_position", Vector2(minion.global_position.x-point.x, minion.global_position.y-point.y) , 0.5)
		minion.move_global(point)
	
	#To będzie git na później jak dodam animację :)
	if path.size() > 0:
		minion.update_grid_position(mapManager.calculate_grid_position(mapManager.main_tilemap, path.get(path.size()-1)))
	
