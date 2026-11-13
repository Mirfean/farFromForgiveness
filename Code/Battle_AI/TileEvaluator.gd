extends Node
class_name TileEvaluator

var default_weights = {
		"attack": 100.0, #Oponent zawsze chce klepać w łeb
		"terrain": 50.0, #Jakiś poison czy inne gówno na ziemi
		"safety": 50.0, #Nie chce dostać w łeb, więc im dalej od oponenta tym lepiej (Strzelcy/magowie)
		"isolation": 25.0, #Nie chce być izolowany, więc im bliżej sojuszników tym lepiej(healer, tank, support)
		"lifeThreshold": 25.0, #Jeśli hp < threshold to użyć potka/umiejki
}

@export var mapManager: MapManager

func get_unit_on_tile(tile: Vector2i, candidates: Array) -> Ludzik:
	for candidate in candidates:
		if candidate is Ludzik and candidate.grid_position == tile:
			return candidate
	return null

#TODO Tylko licznenie jednostek w zasięgu bez bajerów itd
func CountPossibleTargets(starting_pos: Vector2i, min_range: int, max_range: int, sides_to_count: int = GLOBAL.SIDES.all):
	
	var all_units = []
	
	var count := 0
	for unit in all_units:
		if unit.grid_position == starting_pos:
			continue
		
		var distance = GLOBAL._distance(starting_pos, unit.grid_position)
		if distance < min_range or distance > max_range:
			continue
	
	return count

#ALLIES-ENEMIES-NEUTRAL 010 <- enemies
func getUnitsDueSides(side: GLOBAL.SIDES) -> String:
	if side == GLOBAL.SIDES.all:
		return "111"
	
	var result = "000"

	if GLOBAL.SIDES.allies or GLOBAL.SIDES.al_ne:
		result[0] = 1
	if GLOBAL.SIDES.enemy or GLOBAL.SIDES.en_ne:
		result[1] = 1
	if GLOBAL.SIDES.neutral or GLOBAL.SIDES.en_ne or GLOBAL.SIDES.al_ne:
		result[2] = 1
	print("Units " + result)
	return result
