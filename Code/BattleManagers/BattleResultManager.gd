extends Node
class_name BattleResultManager

#TODO później to zmienić, teraz niech to działa cholerstwo
enum requirement
{
	win,
	lose,
	optional
}

@export var teamsManager: BattleTeamsManager
@export var battleCounter: BattleCounter

var winRequirements: Dictionary
var optionalRequirements: Dictionary
var loseRequirements: Dictionary



func updateWinRequirements():
	pass 
	
func updateLoseRequirements():
	pass 

func updateOptionalRequirements():
	pass



func checkAllRequirements():
	for req in loseRequirements:
		if checkReq(req):
			print_debug(req, " BATTLE LOST!!!")
			#TODO Signal albo tu jakoś zakończyć bitwę
	
	for req in winRequirements:
		if checkReq(req):
			print_debug(req, " COMPLETED!!!")
			#TODO Dodać do zrobionych winReq i sprawdzić czy jeszcze jakiś został, wtedy win :D (Ale to
	
	for req in optionalRequirements:
		if checkReq(req):
			print_debug(req, " SIDE QUEST COMPLETED!!!")
			#TODO optional checki :D
	
func checkReq(req: r_battle_requirement):
	match req:
		r_battle_requirement.req_type.dead_all_enemies:
			if len(teamsManager.EnemyTeam) == 0:
				print_debug("ALL ENEMIES DIED!")
		r_battle_requirement.req_type.dead_all_allies:
			if len(teamsManager.PlayerTeam) == 0:
				print_debug("ALL ALLIES DIED!")
			pass
	pass
