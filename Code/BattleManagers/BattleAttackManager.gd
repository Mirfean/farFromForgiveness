extends Node
class_name BattleAttackManager

@export var teamManager: BattleTeamsManager
@export var reqs: BattleResultManager

func preview_attack(attacker: Ludzik,chosen_attack: String, defender: Ludzik):
	#TODO chosen attack jakoś później rozkminić
	var attacker_weapon = attacker.stats.weapon_stats
	var defender_weapon = defender.stats.weapon_stats
	calculate_damage()

func calculate_damage():
	print_debug("calculating dmg...")

#TODO Może te dane będą wysyłane przy preview?
func perform_attack(attacker: Ludzik, weapon: weapon_info, defender: Ludzik):
	if not defender:
		print_debug("Hitting empty space")
		return
	var attacker_weapon = weapon
	
	#TODO sprawdzić jeszcze czy defender może odpowiedzieć :>
	var defender_weapon = defender.stats.weapon_stats
	
	
	var def_alive = defender.modify_hp(-attacker_weapon.power)
	if not def_alive:
		teamManager.find_and_kill(defender)
		
	if counter_check(attacker, defender) and def_alive:
		var att_alive = attacker.modify_hp(-defender_weapon.power)
		if not att_alive:
			teamManager.find_and_kill(attacker)
	
	print("Hp after attack %s/%s vs %s/%s" % [attacker.stats.hp,attacker.stats.max_hp, defender.stats.hp, defender.stats.max_hp])
	#TODO Dodać tutaj post-attack checki typu -> Wyślij do broni że spada jej wytrzymałość, zużywają się rzeczy, spada mana itd

func counter_check(attacker: Ludzik, defender: Ludzik) -> bool:
	
	# Jeśli zasięg broni git
	
	return true

#TODO Dodać żeby móc to robić na puste pola później?
func perform_item(user: Ludzik, item: BattleItem, target: Ludzik) -> bool:
	var item_after_mods = item
	#TODO Klasa postaci jak medyk czy bomber ma wpływ
	#TODO Rodzaj itemu też może mieć znaczenie względem samego efektu
	
	#TODO Tutaj rzeczy które można rzucić na puste pole, bez przeciwnika
	
	if not target:
		return false
	
	#Healing
	if item_after_mods.tags.has(BattleItem.BattleItemTag.Healing):
		target.modify_hp(item_after_mods.power)
	
	item.use()
	return true
