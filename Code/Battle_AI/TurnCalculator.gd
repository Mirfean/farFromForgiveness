extends Node
class_name TurnCalculator

@export var mapManager: MapManager

@export var enemyValueCalculator: EnemyValueCalculator

func calculate_early_turn_moves(unit: Ludzik):
	var unit_value = enemyValueCalculator.calculate_moves(unit)
	if unit_value.is_empty():
		print_debug("No moves available! Minion will wait")
		return {"action": "wait"}
	unit_value = sort_moves(unit_value)
	#Później wrzucić jakieś może top 10 i wybrać najlepszy względem czegoś
	for move in unit_value:
		print("Move", move)
	return unit_value[0]
	
func sort_moves(moves: Dictionary) -> Array:
	var keys = moves.keys()
	keys.sort_custom(func(a, b): return moves[a] > moves[b])
	for key in keys:
		print(key, ": ", moves[key])
	return keys
