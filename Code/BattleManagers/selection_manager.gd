extends Node
class_name selection_module

@export var selection_box: Sprite2D
@export var target_box: Sprite2D
@export var selection_camera: Camera2D

var selection_minions: Array[Ludzik]
var selection_index: int = 0

func start_selection():
	selection_box.visible = true
	
func stop_selection():
	selection_box.visible = false
	selection_box.global_position = Vector2(1000, 1000)

func move_box(pos: Vector2, char_select = true):
	selection_box.global_position = pos
	if char_select:
		move_camera(pos)

func move_camera(pos: Vector2):
	selection_camera.global_position = pos

func next_minion(side: bool):
	if side:
		selection_index += 1
	else:
		selection_index -= 1
		
	if selection_index < 0:
		selection_index = len(selection_minions) - 1
	elif selection_index >= len(selection_minions):
		selection_index = 0
	
	move_box(selection_minions[selection_index].global_position)

func clear():
	selection_minions.clear()
	selection_index = 0
