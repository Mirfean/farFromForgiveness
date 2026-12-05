@icon("res://addons/at-icons/node/node_graph_root.svg")
extends Node
class_name BattleTurnManager

enum battle_phase {
	start,
	player,
	enemy,
	neutral,
	end
}

@export var BattleStateMachine: State_Factory_Battle
@export var movementManager: MovementManager
@export var mapManager: MapManager
@export var attackManager: BattleAttackManager
@export var selectionModule: selection_module

@export var TeamsManager: BattleTeamsManager
@export var enemyAiManager: BattleEnemyAiManager

@export_category("Items")
@export var ItemManager: BattleItemsManager
@export var ItemPreparer: BattleItemPreparer
@export var Minion_Items: Dictionary = {}

@export var battleReqs: BattleResultManager

var current_phase: battle_phase = battle_phase.player

var current_minion: Ludzik
var CURRENT_ACTION: String
var current_prop: PropObject
var current_target_position: Vector2i
var current_target: Ludzik

var minions_this_turn: Dictionary

var movement_path: Array = []

func _ready() -> void:
	var debug_phase = battle_phase.enemy
	connect_state_signals()
	TeamsManager.setup_teams()
	start_phase()
	
	match debug_phase:
		battle_phase.player:
			begin_player_phase()
		battle_phase.enemy:
			begin_enemy_phase()
	
	ItemPreparer.prepare_items(Minion_Items, TeamsManager.get_teams())

func connect_state_signals() -> void:
	if not BattleStateMachine:
		return
	
	if movementManager:
		movementManager.MoveCurrentMinion.connect(move_minion)
		
	ItemManager.itemSelected.connect(item_selected)
	
	var choose_minion_state = BattleStateMachine.get_state("Bstate_player_choose_minion")
	if choose_minion_state and choose_minion_state.has_signal("minion_selected"):
		choose_minion_state.minion_selected.connect(on_minion_selected)
	if choose_minion_state and choose_minion_state.has_signal("change_minion"):
		choose_minion_state.change_minion.connect(on_minion_change)
		
	var player_movement = BattleStateMachine.get_state("Bstate_movement")
	if player_movement and player_movement.has_signal("startMovement"):
		player_movement.startMovement.connect(start_move_minion)
	if player_movement.has_signal("confirmMovement"):
			player_movement.confirmMovement.connect(stop_move_minion)

	var choose_action_state = BattleStateMachine.get_state("Bstate_action_selection")
	if choose_action_state and choose_action_state.has_signal("action_selected"):
		choose_action_state.action_selected.connect(on_action_selected)

	var choose_target_state = BattleStateMachine.get_state("Bstate_player_choose_target")
	if choose_target_state: 
		if choose_target_state.has_signal("target_selected"):
			choose_target_state.target_selected.connect(on_target_selected)
		if choose_target_state.has_signal("moved_to"):
			choose_target_state.moved_to.connect(show_affected_cells)
				
	var attack_state = BattleStateMachine.get_state("Bstate_attack")
	if attack_state and attack_state.has_signal("attack_performed"):
		attack_state.attack_performed.connect(minion_attack)
	
	var revert_movement_state = BattleStateMachine.get_state("Bstate_movement")
	if revert_movement_state:
		if revert_movement_state.has_signal("revertMovement"):
			revert_movement_state.revertMovement.connect(revert_selection)
	
	var after_player_action = BattleStateMachine.get_state("Bstate_player_end_action")
	if after_player_action:
		if after_player_action.has_signal("action_performed"):
			after_player_action.action_performed.connect(finish_action)
			after_player_action.selectionModule = selectionModule
			print_debug("action end")
	
	var after_player_turn = BattleStateMachine.get_state("Bstate_player_end_turn")
	if after_player_turn:
		if after_player_turn.has_signal("end_player_turn"):
			after_player_turn.end_player_turn.connect(end_player_turn)
			
	var enemy_choose_minion = BattleStateMachine.get_state("Bstate_enemy_choose_minion")
	if enemy_choose_minion:
		if enemy_choose_minion.has_signal("StartCalculation"):
			enemy_choose_minion.StartCalculation.connect(CalculatePossibleMoves)
	
	var enemy_end_turn = BattleStateMachine.get_state("Bstate_enemy_end_turn")
	if enemy_end_turn:
		if enemy_end_turn.has_signal("ready_for_next_turn"):
			enemy_end_turn.ready_for_next_turn.connect(end_enemy_turn)
	
	

#One time on start of battle
func refresh_player_minions() -> void:
	selectionModule.clear()
	print_debug("Refresh player's minions")
	TeamsManager.refresh_team(GLOBAL.SIDES.allies)
	for minion in TeamsManager.get_team(GLOBAL.SIDES.allies):
		if minion is Ludzik:
			selectionModule.selection_minions.append(minion) 
			minion.used_this_turn = false

func refresh_enemy_minions() -> void:
	print_debug("Refresh enemies")
	TeamsManager.refresh_team(GLOBAL.SIDES.enemy)
	for minion in TeamsManager.EnemyTeam:
		if minion is Ludzik:
			minion.used_this_turn = false

func cleaner():
	current_minion = null
	current_target_position = Vector2i(-4444,-5555)
	movementManager.cleaner()

#region PHASES

func start_phase():
	update_grid_pos_for_selection(mapManager.set_grid_positions(TeamsManager.PlayerTeam))
	update_grid_pos_for_selection(mapManager.set_grid_positions(TeamsManager.EnemyTeam))

func begin_player_phase() -> void:
	cleaner()
	current_phase = battle_phase.player
	refresh_player_minions()
	minions_this_turn = mapManager.set_grid_positions(TeamsManager.PlayerTeam)
	update_grid_pos_for_selection(minions_this_turn)
	
	next_player_turn()

func begin_enemy_phase() -> void:
	cleaner()
	current_phase = battle_phase.enemy
	refresh_enemy_minions()
	minions_this_turn = mapManager.set_grid_positions(TeamsManager.EnemyTeam)
	update_grid_pos_for_selection(minions_this_turn)
	start_enemy_round()

func next_player_turn():
	movement_path.clear()
	cleaner()
	start_selection_by_module(0)

func end_player_turn():
	begin_enemy_phase()
	
	pass

func start_enemy_round():
	print("Enemy turn")
	pass
	
func end_enemy_turn():
	begin_player_phase() 
	
func start_selection_by_module(id: int):
	selectionModule.start_selection()
	selectionModule.move_box(selectionModule.selection_minions[0].global_position)

func on_minion_change(side: bool):
	selectionModule.next_minion(side)

func on_minion_selected(id: int) -> void:
	current_minion = selectionModule.selection_minions[selectionModule.selection_index]
	print_debug(current_minion.name)
	selectionModule.stop_selection()

func revert_selection():
	movementManager.revertMovement()
	movementManager.cleaner()
	current_minion = null
	selectionModule.start_selection()
	
func start_move_minion():
	if current_minion == movementManager.current_minion:
		print_debug("Some backing?")
		return
	movementManager.setup_new_minion(current_minion)
	movementManager.highlight_movement_range(current_minion.grid_position, current_minion.movement)

func move_minion(move: Vector2i):
	current_minion.move(move)
	
func stop_move_minion():
	var minions_on_pos = check_minion_on_position(current_minion.grid_position)
	if minions_on_pos.size() > 1:
		print_debug("No, you can't stay here, move along!")
	else:
		#TODO Poprawić to później żeby nie było takie ble
		BattleStateMachine.get_state("Bstate_movement").confirmDestination()

func on_target_selected(target: Vector2i) -> void:
	#Przekazanie pola z grida bo można by atakować też puste pola by zastawiać pułapki itd
	current_target_position = target
	var target_object = check_minion_on_position(current_target_position)
	if target_object.size() > 0:
		current_target = target_object[0]

func minion_attack() -> void:
	current_minion.used_this_turn = true
	match CURRENT_ACTION:
		"ATTACK":
			attackManager.perform_attack(current_minion, current_prop, current_target)
		"ITEM":
			if attackManager.perform_item(current_minion, current_prop, current_target):
				print("Success item use")
			else:
				print("Incorrent item use")

func finish_action() -> void:
	if selectionModule.selection_minions.has(current_minion):
		selectionModule.selection_minions.erase(current_minion)
	minions_this_turn.erase(current_minion)
	cleaner()

func on_action_selected(action: String) -> void:
	match action:
		"MOVE":
			BattleStateMachine.get_state("Bstate_movement").Enter()
		"ATTACK":
			CURRENT_ACTION = "ATTACK"
			print_debug("ATTACK")
			#TODO Przerzucić to później do wyboru broni(jeśli więcej niż jedna)
			current_prop = current_minion.stats.weapon_stats
			show_targetable()
		"ITEM":
			CURRENT_ACTION = "ITEM"
			show_items()
		"END_TURN":
			print("Koniec rundy")
		#BattleStateMachine.get_state("Bstate_player_end").Enter()

func clear_targetable():
	mapManager.tilemap_ui.clear()

func show_targetable():
	var target_state: Bstate_player_choose_target = BattleStateMachine.get_state("Bstate_player_choose_target")
	target_state.setup_targeting(mapManager, selectionModule, get_targetable())

func on_battle_started() -> void:
	#TODO Dodać logikę startu bitwy
	pass

func on_battle_ended() -> void:
	#TODO Dodać logikę końca bitwy
	print_debug("Battle is complete!")
	pass

func reset_turn_flags() -> void:
	print_debug("New turn")
	for minion in TeamsManager.PlayerTeam:
		if minion is Ludzik:
			minion.used_this_turn = false
	begin_player_phase()
	
func update_grid_pos_for_selection(minions: Dictionary):
	for key in minions:
		var indexik = selectionModule.selection_minions.find(minions[key])
		if indexik >= 0:
			selectionModule.selection_minions[indexik].grid_position.x = key.x
			selectionModule.selection_minions[indexik].grid_position.y = key.y

func get_targetable() -> Array:
	# TODO Wziąć od gracza zasięg broni
	var max_range = current_prop.max_range
	var min_range = current_prop.min_range
	var reachable_cells = calculate_reachable_cells(current_minion.grid_position, max_range, min_range)
	print(reachable_cells)
	mapManager.draw_range(reachable_cells, MapManager.tilemap_type.path, MapManager.highlight_type.target)
	return reachable_cells

func calculate_reachable_cells(minion_pos: Vector2i, max_range: int, min_range: int) -> Array[Vector2i]:
	var result = {}
	for x in range(-max_range, max_range+1):
		for y in range(-max_range, max_range+1):
			var distance = abs(x) + abs(y)
			if distance >= min_range and distance <= max_range:
				result[Vector2i(minion_pos.x+x,minion_pos.y+y)] = true
	return result.keys() as Array[Vector2i]

func check_minion_on_position(position: Vector2i) -> Array[Ludzik]:
	var minions_on_pos = [] as Array[Ludzik]
	for p_minion in TeamsManager.PlayerTeam:
		if p_minion.grid_position == position:
			minions_on_pos.append(p_minion)
	for e_minion in TeamsManager.EnemyTeam:
		if e_minion.grid_position == position:
			minions_on_pos.append(e_minion)
	return minions_on_pos
	
func show_affected_cells(cell: Vector2i):
	print("Showing affected")
	mapManager.draw_range([cell], MapManager.tilemap_type.affected, MapManager.highlight_type.affected)

#region Items

func show_items():
	print("Pokaz mi swoje towary")
	ItemManager.show_items(current_minion.equipment)

func item_selected(id: int):
	current_prop = current_minion.equipment[id]
	show_targetable()

#endregion

#region EnemyAI

func CalculatePossibleMoves():
	print("Calculating...")
	await get_tree().process_frame
	
	
	
#endregion
