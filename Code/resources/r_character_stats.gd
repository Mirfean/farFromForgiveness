extends Resource
class_name r_character_stats

@export var hp: int
@export var movement: int
@export var additional_movement: int
@export var attack: int
@export var defence: int
@export var crit_chance: float

@export var char_class: character_class
@export var weapons: Array[r_weapon]
@export var items: Array[r_BattleItem]
