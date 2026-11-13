extends Node
class_name MapManager

#TEMPORARY
const grid_start = Vector2i(-64, -64)
const cell_size = 16

var astargrid: AStarGrid2D
@export var main_tilemap: TileMapLayer
@export var tilemap_ui: TileMapLayer
@export var tilemap_affected: TileMapLayer

var map_size: Vector2i

enum tilemap_type{
	main,
	path,
	affected
}

enum highlight_type{
	target,
	affected
}

var path_highlight = Vector2i(8,9)
var target_highlight = Vector2i(9,8)
var affected_highlight = Vector2i(8,8)

func _ready() -> void:
	astargrid = AStarGrid2D.new()
	#print(astargrid.get_id_path(Vector2i(0, 0), Vector2i(0, 3)))
	#TODO move it later to resource loader for map
	map_size = Vector2i(256, 256)
	astargrid.region = Rect2i(grid_start.x, grid_start.y, map_size.x, map_size.y)
	astargrid.cell_size = Vector2i(cell_size, cell_size)
	
	astargrid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astargrid.default_compute_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astargrid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_MANHATTAN
	astargrid.update()
	set_obstacles()
	setup_grid_from_tilemap()
	astargrid.update()
	

func set_obstacles():
	for x in range(map_size.x + grid_start.x, map_size.x):
		for y in range(map_size.y + grid_start.y, map_size.y):
			var coords = Vector2i(x, y)
			var tile_data = main_tilemap.get_cell_tile_data(coords)
			
			if tile_data:
				var is_solid = tile_data.get_custom_data("is_solid")
				var move_cost = tile_data.get_custom_data("move_cost")
				
				if is_solid:
					astargrid.set_point_solid(coords, true)
				elif move_cost:
					astargrid.set_point_weight_scale(coords, move_cost)

func apply_mud_effect(target_tile: Vector2i):
	#TODO ADD mud tile
	main_tilemap.set_cell(target_tile, 1, Vector2i(2, 0))
	astargrid.set_point_weight_scale(target_tile, 3.0)

func setup_grid_from_tilemap():
	astargrid.update()

	for cell in main_tilemap.get_used_cells():
		var tile_data: TileData = main_tilemap.get_cell_tile_data(cell)
		
		if tile_data != null:
			var is_solid: bool = tile_data.get_custom_data("is_solid")
			var move_cost: float = tile_data.get_custom_data("move_cost")
			
			if is_solid:
				astargrid.set_point_solid(cell, true)
			elif move_cost > 0:
				astargrid.set_point_weight_scale(cell, move_cost)

func calculate_grid_position(map: TileMapLayer, pos: Vector2) -> Vector2i:
	return map.local_to_map(map.to_local(pos))

func set_grid_positions(list: Array) -> Dictionary:
	var result = {}
	for minion in list:
		result[calculate_grid_position(main_tilemap, minion.global_position)] = minion
	return result
	
func draw_range(cells: Array, tilemap: tilemap_type = tilemap_type.path, target: highlight_type = highlight_type.target):
	var highlight = Vector2i.ZERO
	match target:
		highlight_type.target:
			highlight = target_highlight
		highlight_type.affected:
			highlight = affected_highlight
	
	match tilemap:
		tilemap_type.main:
			draw(cells, main_tilemap, highlight, false)
		tilemap_type.path:
			draw(cells, tilemap_ui, highlight)
		tilemap_type.affected:
			draw(cells, tilemap_affected, highlight)
	
#TODO Później później zmienić new_cell żeby też warstwę inną podawał jak będę miał więcej różnych tilemap :>
func draw(cells: Array, tilemap: TileMapLayer, new_cell: Vector2i, clear: bool = true):
	if clear:
		tilemap.clear()
	for cell in cells:
		tilemap.set_cell(Vector2i(cell.x,cell.y), 0, new_cell)

func clean_all():
	tilemap_ui.clear()
	tilemap_affected.clear()

func is_cell_in_map(cell: Vector2i) -> bool:
	return astargrid.is_in_bounds(cell.x,cell.y)
