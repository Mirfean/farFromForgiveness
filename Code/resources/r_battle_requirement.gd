extends Resource
class_name r_battle_requirement

enum req_type
{
	dead_all_enemies, # Pokonanie wszystkich ludzików
	dead_all_allies, # Stracenie wszystkich ludzików
	dead_allies, # Stracenie X sojuszników
	dead_enemies, # Zabicie X przeciwników
	dead_ally, # Zabity konkretny sojusznik
	dead_enemy, # Zabity konkretny oponent
	control_cell, # Przejęcie jakiegoś pola
	control_cell_for, #Kontrolowanie pola przez X rund
	round_count # Licznik rund
}

@export_category("Base")
@export var title: String
@export var type: req_type

@export_category("Additional info")
@export var number: int
@export var obj_name: Array[String]
@export var obj_cell: Array[Vector2i]
#TODO dodać więcej później

@export_category("Additional req")
@export var check_on_battle_end: bool
