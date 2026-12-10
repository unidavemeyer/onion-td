class_name Tower
extends StaticBody2D

var collision_shape: CollisionShape2D

"""The shape used by the CollisionShape2D"""
var shape: Shape2D

"""The size of the tower's base. Standard at 32x32"""
static var tower_size: Vector2i = Vector2i(32, 32)

var sprite: AnimatedSprite2D
var sprite_frames: SpriteFrames

var cost: int = 4


func _init(build_position: Vector2, sprite_offset: Vector2i = Vector2i(0, 0)) -> void:
	# Create the CollisionShape for this tower
	# NOTE: To do so in the editor/scene would mean Tower.new() wouldn't work
	collision_shape = CollisionShape2D.new()
	add_child(collision_shape)
	shape = RectangleShape2D.new()
	collision_shape.shape = shape
	shape.size = tower_size
	
	sprite = AnimatedSprite2D.new()
	add_child(sprite)
	sprite.sprite_frames = sprite_frames
	# BB: May not be needed; might default to this
	sprite.play("idle")
	# BB: Is this needed? I worry it might unnecessarily loop a single frame otherwise. Could just animate the fire and make it obsolete
	sprite.pause()
	
	move_to(build_position)

func move_to(tile: Vector2):
	var tile_position
	var maps
	
	# If this function is called from init (e.g. at a placeholder position), then we shouldn't enable the placeholder tile.
	# However, if the node is ready, then init and this functon have already long since run and the tower is already in position
	if is_node_ready():
		maps = get_node("/root/Main/Maps")
		tile_position = maps.get_nearest_tile(global_position)
		Constants.navigation_grid.enable_tile(tile_position)
	else:
		await ready
		maps = get_node("/root/Main/Maps")
	
	tile_position = tile
	Constants.navigation_grid.disable_tile(tile_position)
	global_position = maps.get_pixel_position(tile_position)
