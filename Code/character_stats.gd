extends Node2D
class_name character_stats

@export var hp: int
@export var max_hp: int
@export var movement: int
@export var additional_movement: int
@export var attack: int
@export var defence: int
@export var crit_chance: float
@export var weapons: Array[weapon_info]
@export var weapon_stats: weapon_info
@export var char_class: character_class


func load_resource(stats: r_character_stats):
	hp = stats.hp
	max_hp = stats.hp
	movement = stats.movement
	additional_movement = stats.additional_movement
	attack = stats.attack
	defence = stats.defence
	crit_chance = stats.crit_chance
	char_class = stats.char_class
	
	#Sektor brońkowy
	for w in stats.weapons:
		var new_weapon = weapon_info.new()
		new_weapon.load_resource(w)
		weapons.append(new_weapon)
	if weapons.size() > 0:
		weapon_stats = weapons[0]
