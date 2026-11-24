extends Resource
class_name character_class

@export_category("Basic info")
@export var class_title: String

@export_category("Weights")
@export_range(0, 100) var weightAttack
@export_range(0, 100) var weightTerrain
@export_range(0, 100) var weightSafety
@export_range(0, 100) var weightIsolation

@export_category("Limits of class")
@export var available_weapon_types: Array
@export var available_spells: Array
@export var counters_per_turn: int = 1
