extends Node
class_name BattleResultManager

#TODO później to zmienić, teraz niech to działa cholerstwo
enum requirement
{
	win,
	lose,
	optional
}

@export var stateMachine: State_Factory_Battle
@export var teamsManager: BattleTeamsManager
@export var battleCounter: BattleCounter

@export var winRequirements: Dictionary[r_battle_requirement, bool]
@export var optionalRequirements: Dictionary[r_battle_requirement, bool]
@export var loseRequirements: Dictionary[r_battle_requirement, bool]

@export var completed: Array

func _ready() -> void:
	for x in loseRequirements:
		print_debug(x ," ", loseRequirements[x])
	for y in winRequirements:
		print_debug(y, " ", winRequirements[y])

func updateWinRequirements():
	pass 
	
func updateLoseRequirements():
	pass 

func updateOptionalRequirements():
	pass

func checkAllRequirements() -> bool:
	for req in loseRequirements:
		loseRequirements[req] = checkReq(req)
	
	for req in winRequirements:
		winRequirements[req] = checkReq(req)
		
	for req in optionalRequirements:
		optionalRequirements[req] = checkReq(req)
	
	return checkBattleStatus()
	
func checkBattleStatus() -> bool:
	
	if loseRequirements.values().any(func(v: bool) -> bool: return v):
		print_debug("BATTLE LOST!!!")
		return true
	
	if winRequirements.values().all(func(v: bool) -> bool: return v):
		print_debug("BATTLE WON!!!")
		return true
	
	for req in optionalRequirements:
		if optionalRequirements[req]:
			print_debug(req, " SIDE QUEST COMPLETED!!!")
			#TODO optional checki :D
	
	return false
	
func checkReq(req: r_battle_requirement):
	match req.type:
		r_battle_requirement.req_type.dead_all_enemies:
			if len(teamsManager.EnemyTeam) == 0:
				print_debug("ALL ENEMIES DIED!")
				return true
		r_battle_requirement.req_type.dead_all_allies:
			if len(teamsManager.PlayerTeam) == 0:
				print_debug("ALL ALLIES DIED!")
				return true
		_:
			return false
	return false
