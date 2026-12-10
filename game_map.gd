# Tool scripts are super cool! They let us visualize stuff within the editor itself!
@tool

class_name Map
extends TileMapLayer

@export var size: Vector2i:
	set(value):
		size = value
		queue_redraw()
@export var entrance_cell: Vector2i:
	set(value):
		entrance_cell = value
		queue_redraw()
@export var exit_cell: Vector2i:
	set(value):
		exit_cell = value
		queue_redraw()

@export var entrance_color: Color = Color.GREEN:
	set(value):
		entrance_color = value
		queue_redraw()
@export var exit_color: Color = Color.RED:
	set(value):
		exit_color = value
		queue_redraw()
@export var level_bounds_color: Color = Color.YELLOW:
	set(value):
		level_bounds_color = value
		queue_redraw()

var nav_grid: NavGrid = Constants.navigation_grid

func _enter_tree() -> void:
	request_ready()

func _ready() -> void:
	nav_grid.set_grid_size(size)
	nav_grid.path_start_cell = entrance_cell
	nav_grid.path_end_cell = exit_cell
	nav_grid.update_path()
	
	Constants.wave_generator.spawn_cell = entrance_cell

func _draw() -> void:
	var entrance_cell_outline: Rect2i = Rect2i(get_cell_corner(entrance_cell), tile_set.tile_size)
	var exit_cell_outline: Rect2i = Rect2i(get_cell_corner(exit_cell), tile_set.tile_size)
	
	draw_rect(entrance_cell_outline, entrance_color, false)
	draw_rect(exit_cell_outline, exit_color, false)
	
	if Engine.is_editor_hint():
		var map_outline: Rect2i = Rect2i(Vector2i.ZERO, size * tile_set.tile_size)
		draw_rect(map_outline, level_bounds_color, false)

"""Gets the top-left corner of a cell (in pixels) in local space."""
func get_cell_corner(cell_position: Vector2i):
	return cell_position * tile_set.tile_size
