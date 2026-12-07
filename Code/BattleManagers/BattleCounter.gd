extends Node
class_name BattleCounter

@export var teamsManager: BattleTeamsManager

@export var counters: Dictionary 
const default_values: Dictionary = {"rounds":0, "ally_deaths":0, "enemy_deaths":0} 

func _ready() -> void:
	counters.clear()
	setDefaultCounters()
	teamsManager.AllyDied.connect(ally_died)
	teamsManager.EnemyDied.connect(enemy_died)

func setDefaultCounters():
	for x in default_values:
		counters[x] = default_values[x]

func ally_died(minion: Ludzik):
	counters["ally_deaths"] += 1

func enemy_died(minion: Ludzik):
	counters["enemy_deaths"] += 1
