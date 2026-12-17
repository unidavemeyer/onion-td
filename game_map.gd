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
		nav_grid.path_start_cell = entrance_cell
		Constants.wave_generator.spawn_cell = entrance_cell
		queue_redraw()

@export var exit_cell: Vector2i:
	set(value):
		exit_cell = value
		nav_grid.path_end_cell = exit_cell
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

@export var enemy_path_node_color: Color = Color.DARK_BLUE:
	set(value):
		enemy_path_node_color = value
		queue_redraw()

@export var enemy_path_line_color: Color = Color.DARK_CYAN:
	set(value):
		enemy_path_line_color = value
		queue_redraw()



@export var enemy_path_node_radius: int = 4:
	set(value):
		enemy_path_node_radius = value
		queue_redraw()

@export var enemy_path_line_width: int = 2:
	set(value):
		enemy_path_line_width = value
		queue_redraw()

@export_tool_button("Refresh guidelines") var redraw_action = queue_redraw
@export_tool_button("Refresh obstacles") var refresh_action = refresh_obstacles_nav_grid

var nav_grid: NavGrid = Constants.navigation_grid
var enemy_path: PackedVector2Array

var obstacle_types: Dictionary = {
	# Fork (atlas coords (0, 0)) is a vertical 1x2.
	Vector2i(0, 0): Vector2i(1, 2)
}
var obstacle_atlas_source_id: int = 1

# Makes sure that the _ready() function is run when you change scene tabs in the editor, not just when you first open the scene.
func _enter_tree() -> void:
	request_ready()

# Tool scripts make _ready() run inside the editor.
func _ready() -> void:
	nav_grid.set_grid_size(size)
	nav_grid.path_start_cell = entrance_cell
	nav_grid.path_end_cell = exit_cell
	nav_grid.update_path()
	
	# Place the obstacles as impassable tiles.
	refresh_obstacles_nav_grid()
	
	enemy_path = nav_grid.get_generic_path()
	
	# BB: It's a little strange to tell the wave generator the entrance cell during the editor.
	# BB: Could this cause the wave generator to run unwanted code during the editor?
	Constants.wave_generator.spawn_cell = entrance_cell

func _draw() -> void:
	var entrance_cell_outline: Rect2i = Rect2i(get_cell_corner_pos(entrance_cell), tile_set.tile_size)
	var exit_cell_outline: Rect2i = Rect2i(get_cell_corner_pos(exit_cell), tile_set.tile_size)
	
	var is_filled: bool = false
	
	draw_rect(entrance_cell_outline, entrance_color, is_filled)
	draw_rect(exit_cell_outline, exit_color, is_filled)
	
	if Engine.is_editor_hint():
		var map_outline: Rect2i = Rect2i(Vector2i.ZERO, size * tile_set.tile_size)
		draw_rect(map_outline, level_bounds_color, is_filled)
		
		if enemy_path and len(enemy_path) >= 2:
			# NOTE: In Godot, range() is inclusive, exclusive on the start and end values, respectively, and starts at zero. This matches indices.
			for point in range(len(enemy_path)):
				var start_pixel_pos = enemy_path[point]
				
				# Don't try to draw a line starting at the endpoint...
				if point < len(enemy_path) - 1:
					var end_pixel_pos = enemy_path[point + 1]
					draw_line(start_pixel_pos, end_pixel_pos, enemy_path_line_color, enemy_path_line_width)
				
				draw_circle(start_pixel_pos, enemy_path_node_radius, enemy_path_node_color)

"""Gets the top-left corner of a cell (in pixels) in local space."""
func get_cell_corner_pos(cell_position: Vector2i):
	return cell_position * tile_set.tile_size

"""Check the tilemap for any obstacles, then disable nav-grid tiles based on that."""
func refresh_obstacles_nav_grid():
	# Reset any already-disabled tiles
	nav_grid.clear_grid()
	
	var used_cells: Array[Vector2i] = get_used_cells_by_id(obstacle_atlas_source_id)
	
	for cell in used_cells:
		var cell_atlas_coords: Vector2i = get_cell_atlas_coords(cell) 
		
		if cell_atlas_coords in obstacle_types.keys():
			# Assume that the cell is in the top-left of the dimensions.
			# This is just the easiest setup to work with programming-wise, and the editor nice-ness isn't worth the hassle to center it.
			var obstacle_dimensions: Vector2i = obstacle_types[cell_atlas_coords]
			
			for x in range(obstacle_dimensions.x):
				for y in range(obstacle_dimensions.y):
					nav_grid.disable_cell(cell + Vector2i(x, y))
	
	enemy_path = nav_grid.get_generic_path()
	queue_redraw()
