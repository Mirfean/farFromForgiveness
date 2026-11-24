extends Node
class_name EnemyValueCalculator

#To brzydko tutaj, później zmienić by gdzie indziej też liczyło
@export var moveManager: MovementManager
@export var teamsManager: BattleTeamsManager
@export var mapManager: MapManager

@export var tileEvaluator: TileEvaluator


#ZROBIĆ PÓŹNIEJ BO WPIERW PLAN TYPU EASY
#Tu tylko znaleźć wszytskie legalne ruchy
func get_all_moves(minion: Ludzik) -> Array:
	var MOVES = []
	var reachable_tiles = moveManager.get_reachable_cells(minion.grid_position, minion.stats.movement)
	
	#Sektor bicia leszczy
	for tile in reachable_tiles:
		#Dla każdego pola wziąć wszystkie jednostki w zasięgu każdej z broni miniona
		for weapon_id in range(minion.stats.weapons.size()):
			var weapon = minion.stats.weapons[weapon_id]
			var targets = get_units_in_range(tile, weapon.min_range, weapon.max_range)
			for target in targets:
				if target.side == minion.side:
					continue
				#Dla każdego celu stworzyć ruch Atak/umiejka-Cel(ludek)
				var move = {"new_position": tile, "action": "attack", "weapon": weapon, "target": target}
				MOVES.append(move)
		
		
		for item_id in range(minion.equipment.size()):
			var item = minion.equipment[item_id]
			var targets = get_units_in_range(tile, item.min_range, item.max_range)
			for target in targets:
				if target == minion:
					continue
				#Dla każdego celu stworzyć ruch Atak/umiejka-Cel(ludek)
				var move = {"new_position": tile, "action": "use_item", "item": item, "target": target}
				MOVES.append(move)
		
		#Tu kiedyś skille i spellki
		#I ucieczka
		#I wykonanie questa miniona(dotarcie gdzie, otworzenie drzwi, wciśnięcie przycisku, podniesienie przedmiotu)
		#Ale jeśli jego celem jest zabicie kogoś czy ochrona kogoś to inna sprawa gdzie indziej :)
	return MOVES


	#Sprawdzić na zasięg broni, premiować mniej ruszania się
	#Sprawdzić jego hp i jeśli ma potka i poniżej threshold to użyć potka
	#Sprawdzić czy ma umiejkę i jeśli tak to użyć jej jeśli warto/jest naładowana
	#W zależności od klasy miniona sprawdzić czy warto się ruszać i atakować, czy lepiej się cofnąć i użyć umiejki/zaklęcia
	#Rzucić heala jeśli jest klasą healera i ktoś jest ranny
func calculate_moves(minion: Ludzik) -> Dictionary:
	var calculated_moves = {}
	
	var all_moves = get_all_moves(minion)
	
	for move in all_moves:
		calculated_moves[move] = 0
		#Wycena ze względu na klasę postaci
		calculated_moves[move] += evaluate_class(minion, move)

		#Wycena ze względu na hp postaci
		calculated_moves[move] += am_I_in_danger(minion, move)

		#Wycena ze względu na to czy mogę zabić przeciwnika
		calculated_moves[move] += can_kill_target(minion, move)

		#Wycena ze względu na pozycję względem przeciwników i sojuszników
		calculated_moves[move] += evaluate_position(minion, move)

		#Wycena ze względu na agresję miniona
		calculated_moves[move] += evaluate_aggression(minion, move)

		#Wycena ze względu na to czy przeciwnik jest w stanie się odegrać (tylko przy ataku? Później może zaklęcie)
		if move["action"] == "attack":
			calculated_moves[move] += revenge_possible(minion, move)
			
	
	#Jeśli nie ma oponentów i jak kogoś/siebie healnąć
	
	
	return calculated_moves


func evaluate_class(minion: Ludzik, move: Dictionary) -> float:
	match move["action"]:
		"attack":
			#Tutaj bardziej skomplikowana wycena bo armor przeciwnika jeszcze musi wejść w grę. Wtedy też przerzucę ten can_kill_target tutaj
			return 5 * move["weapon"].power * (minion.stats.char_class.weightAttack/100.0)
		"use_item":
			var item: BattleItem = move["item"]
			if item.tags.has(BattleItem.BattleItemTag.Healing):
				#Tu na pewno coś od healowania w zależności od thresholda hp, ale na razie niech będzie tak
				if minion.stats.hp/minion.stats.max_hp < 0.25:
					return 10.0
			if item.tags.has(BattleItem.BattleItemTag.Offensive):
				return 3 * item.power * (minion.stats.char_class.weightAttack/100.0)
			return 0.0
		_:
			return 0.0

func am_I_in_danger(minion: Ludzik, move: Dictionary) -> float:
	return 0.0

func can_kill_target(minion: Ludzik, move: Dictionary) -> float:
	if move["action"] == "attack":
		var target = move["target"]
		if target.stats.hp <= move["weapon"].power:
			return 1234.0
	elif move["action"] == "use_item":
		var target = move["target"]
		var item: BattleItem = move["item"]
		if item.tags.has(BattleItem.BattleItemTag.Offensive) and target.stats.hp <= item.power:
			return 1234.0
	return 0.0

func evaluate_position(minion: Ludzik, move: Dictionary) -> float:
	#TODO
	return 0.0

func revenge_possible(minion: Ludzik, move: Dictionary) -> float:
	#TODO
	return 0.0

func evaluate_aggression(minion: Ludzik, move: Dictionary) -> float:
	#TODO
	return 0.0

"""
Before 
- Odpalac się przy jakimś event albo odległości
- Akcje specjalne (z delayem lub bez)

First check
- Cel zabicia/dotarcia gdzieś
- Rola postaci
- Threshold na bycie rannym
- Poziom agresji
- Siła broni/zaklęć
- Pozycjonowanie względem przeciwników
- Revenge na przeciwniku
- Big game hunter <-> Small catcher

Remover
Atakować neutralii tak/tak, ale ignore playera/tak, ale ignore enemy/nie 

Modifiers
- Ustawienie gdy jesteś healerem/tankiem/dps
- Preferencja broni
"""

func get_units_in_range(starting_pos: Vector2i, min_range: int, max_range: int) -> Array:
	var all_units = []
	#Lepiej wziąć wszystkie jednostki patrząc po polach to od razu jest w zasięgu :)
	for x in range(-max_range, max_range + 1):
		for y in range(-max_range, max_range + 1):
			var pos = starting_pos + Vector2i(x, y)
			#Jeszcze min_range trzeba sprawdzić
			if GLOBAL._distance(starting_pos, pos) < min_range:
				continue
			if not mapManager.is_cell_in_map(pos):
				continue
			var unit = teamsManager.get_unit_at_cell(pos)
			if unit != null:
				all_units.append(unit)

	var units_in_range = []
	for unit in all_units:
		if unit.grid_position == starting_pos:
			continue
		
		var distance = GLOBAL._distance(starting_pos, unit.grid_position)
		if distance < min_range or distance > max_range:
			continue
		
		units_in_range.append(unit)
	return units_in_range
