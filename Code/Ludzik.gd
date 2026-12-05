extends CharacterBody2D
class_name Ludzik

const inputs = {
	"move_right": Vector2.RIGHT,
	"move_left": Vector2.LEFT,
	"move_down": Vector2.DOWN,
	"move_up": Vector2.UP
}

@export var id: String

@export var used_this_turn: bool = false

@onready var debug_text: RichTextLabel = $DebugText

@export var raycast: RayCast2D
@export var stats: character_stats
@export var r_stats: r_character_stats

@export var equipment: Array[BattleItem]

@export var movement: int

@export var grid_position: Vector2i

func setup_grid_position(pos: Vector2i):
	grid_position.x = pos.x
	grid_position.y = pos.y

func update_grid_position(move: Vector2i):
	grid_position.x += move.x
	grid_position.y += move.y

func teleport(pos: Vector2i):
	setup_grid_position(pos)
	global_position = Vector2(pos) * GLOBAL.grid_size

func modify_hp(value: int) -> bool:
	#TODO dodać tu później armor
	stats.hp = clamp(stats.hp + value, 0, stats.max_hp)
	debug_text.text = "%s/%s" % [stats.hp, stats.max_hp]
	#TODO jakiś tutaj overheal można dać jeśli postać będzie miała taki perk/klasę
	if stats.hp == 0:
		print_debug(self.name, " died")
		return false
	return true
		
func prepare_eq():
	for r_item in r_stats.items:
		var item := BattleItem.new()
		item.set_item(r_item)
		equipment.append(item)

func use_item(id: int):
	if not equipment[id].use():
		equipment.remove_at(id)
		
func move(vector: Vector2i):
	var destination = Vector2(vector.x, vector.y) * GLOBAL.grid_size
	raycast.target_position = destination
	raycast.force_raycast_update()
	if not raycast.is_colliding():
		global_position += destination
		update_grid_position(vector)
	else:
		var collider = raycast.get_collider()
		print(collider.name)

func move_global(vector: Vector2):
	#Na razie tylko dla enemy więc wywalam ten raycast
	#raycast.target_position = vector
	#raycast.force_raycast_update()
	#if not raycast.is_colliding():
	global_position = vector
	update_grid_position(vector)
	#else:
		#var collider = raycast.get_collider()

func kill_me():
	get_parent().remove_child(self)
	queue_free()
