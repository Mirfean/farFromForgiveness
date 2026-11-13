extends Node
class_name TurnCalculator

@export var mapManager: MapManager

@export var enemyValueCalculator: EnemyValueCalculator


var current_turn_calulation: Dictionary = {} #key -> Ludzik, value -> Dictionary of moves and their values

func calculate_early_turn_moves(units: Array):
	for unit in units:
		var unit_value = enemyValueCalculator.calculate_moves(unit)
		#Posortować movesy po wartości
		unit_value = sort_moves(unit_value)
		current_turn_calulation[unit] = unit_value


func sort_moves(moves: Dictionary) -> Dictionary:
	var keys = moves.keys()
	keys.sort_custom(func(a, b): return moves[a] > moves[b])
	for key in keys:
		print(key, ": ", moves[key])
	return moves
