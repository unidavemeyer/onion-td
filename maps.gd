class_name Maps
extends Node2D

@onready var mapPacked: PackedScene = preload("res://maps/test_map.tscn")
var map: TileMapLayer
var is_ready: bool = false

"""Debug function to initialize maps. Can be generalized later."""
func _ready() -> void:
	# Initialize the selected map
	# NOTE: Its ready function will automatically set up the navgrid for us.
	map = mapPacked.instantiate()
	add_child(map)
	
	# Move the camera to a sensible position (e.g. the center of the map)
	get_node("/root/Main/Camera2D").global_position = get_pixel_position(map.size / 2)
	
	is_ready = true

"""Takes a global position coordinate set (in pixels) and returns the tilemap position of the nearest tile."""
func get_nearest_cell(position: Vector2) -> Vector2i:
	# Converts global to local > local to tilemap coordinates
	return map.local_to_map(map.to_local(position))

"""Returns the global position in pixels of a certain tile on the map."""
func get_pixel_position(tile_position: Vector2i) -> Vector2:
	# Converts tilemap coordinates to local > local to global
	return map.to_global(map.map_to_local(tile_position))

"""Gets the tile closest to the mouse pointer, and returns its position."""
func get_hovered_cell() -> Vector2i:
	return get_nearest_cell(get_global_mouse_position())
