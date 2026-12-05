extends Node
class_name BattleTeamsManager

@export var PlayerContainer: Node
@export var PlayerTeam: Array

@export var EnemyContainer: Node
@export var EnemyTeam: Array

@export var NeutralContainer: Node
@export var NeutralTeam: Array

@export var mapManager: MapManager

signal AllyDied
signal EnemyDied

func setup_teams():
	PlayerTeam = PlayerContainer.get_children() as Array[Ludzik]
	EnemyTeam = EnemyContainer.get_children() as Array[Ludzik]
	NeutralTeam = NeutralContainer.get_children() as Array[Ludzik]
	update_grid_positions()

func refresh_teams():
	PlayerTeam.clear()
	EnemyTeam.clear()
	NeutralTeam.clear()
	setup_teams()


func refresh_team(side: GLOBAL.SIDES):
	match side:
		GLOBAL.SIDES.allies:
			PlayerTeam.clear()
			PlayerTeam = PlayerContainer.get_children() as Array[Ludzik]
		GLOBAL.SIDES.enemy:
			EnemyTeam.clear()
			EnemyTeam = EnemyContainer.get_children() as Array[Ludzik]
		GLOBAL.SIDES.neutral:
			NeutralTeam.clear()
			NeutralTeam = NeutralContainer.get_children() as Array[Ludzik]
	update_grid_positions()

func get_team(side: GLOBAL.SIDES) -> Array:
	match side:
		GLOBAL.SIDES.allies:
			return PlayerTeam
		GLOBAL.SIDES.enemy:
			return EnemyTeam
		GLOBAL.SIDES.neutral:
			return NeutralTeam
		_:
			print("ZLY TEAM???")
			return []

func get_teams() -> Array:
	var teams = []
	teams.append_array(PlayerTeam)
	teams.append_array(EnemyTeam)
	teams.append_array(NeutralTeam)
	
	teams = teams.filter(func(x): return x != null)
	
	return teams
	
	

func get_unit_at_cell(cell: Vector2i) -> Ludzik:
	for unit in get_teams():
		if unit is Ludzik and unit.grid_position == cell:
			return unit
	return null


func update_grid_positions() -> void:
	for unit in get_teams():
		if unit is Ludzik:
			var grid_position: Vector2i = mapManager.calculate_grid_position(mapManager.main_tilemap, unit.global_position)
			unit.setup_grid_position(grid_position)

func find_and_kill(minion: Ludzik):
	if PlayerTeam.has(minion):
		PlayerTeam.erase(minion)
		AllyDied.emit(minion)
	elif EnemyTeam.has(minion):
		EnemyTeam.erase(minion)
		EnemyDied.emit(minion)
	elif NeutralTeam.has(minion): 
		NeutralTeam.erase(minion)
		#TODO signal na neutral jak zacznę dodawać
	await minion.kill_me()

func find_in_team(minion: Ludzik, group: Array):
	for unit in group:
		if minion == unit:
			return minion
	return null
