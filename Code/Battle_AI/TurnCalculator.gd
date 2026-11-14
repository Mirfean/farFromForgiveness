extends Node
class_name TurnCalculator

@export var mapManager: MapManager

@export var enemyValueCalculator: EnemyValueCalculator

func calculate_early_turn_moves(unit: Ludzik):
	var unit_value = enemyValueCalculator.calculate_moves(unit)
	if unit_value.is_empty():
		print_debug("No moves available!")
		return
	unit_value = sort_moves(unit_value)
	#Później wrzucić jakieś może top 10 i wybrać najlepszy względem czegoś
	print("Best move {unit_value.keys()[0]}")
	return unit_value.keys()[0]
	
func sort_moves(moves: Dictionary) -> Dictionary:
	var keys = moves.keys()
	keys.sort_custom(func(a, b): return moves[a] > moves[b])
	for key in keys:
		print(key, ": ", moves[key])
	return moves
