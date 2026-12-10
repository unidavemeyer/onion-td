class_name NavGrid
extends RefCounted

var is_ready: bool = false

var cell_size: Vector2i = Vector2i(32, 32)
var astar_grid: AStarGrid2D = AStarGrid2D.new()
var test_grid: AStarGrid2D = AStarGrid2D.new()
var grid_size: Vector2i

var path_start_cell: Vector2i = Vector2i(0, 0)
var path_end_cell: Vector2i = Vector2i(5,6)

var path: PackedVector2Array

var enemy_parent: Node2D
var maps_parent: Node2D

func _init():
	setup()
	
func setup(grid_size: Vector2i = Vector2i(10, 10)):
	is_ready = false
	#Creates the grid
	@warning_ignore("integer_division")
	self.grid_size = grid_size
	astar_grid.size = grid_size
	astar_grid.cell_size = cell_size
	test_grid.size = grid_size
	test_grid.cell_size = cell_size
	
	#Makes the pathfinding target the center of each square
	@warning_ignore("integer_division")
	astar_grid.offset = cell_size / 2
	test_grid.offset = cell_size / 2
	
	#Allows it to move diagonally unless it is blocked by two towers
	astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	test_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	#NOTE: AStarGrid2D.update() resets all tile data, and thus we don't need to reset tiles
	astar_grid.update()
	test_grid.update()
	
	update_path()
	is_ready = true

func set_grid_size(grid_size: Vector2i):
	is_ready = false
	self.grid_size = grid_size
	astar_grid.size = grid_size
	test_grid.size = grid_size
	#BB: this will reset all tile data, including impassability. Make sure to do this BEFORE constructing towers
	astar_grid.update()
	test_grid.update()
	update_path()
	is_ready = true

func update_path():
	if not enemy_parent:
		await get_needed_nodes()
	
	#BB: could/should this be async?
	path = astar_grid.get_point_path(path_start_cell, path_end_cell)
	for enemy in enemy_parent.get_children():
		# NOTE: The wave generator is a child of the enemy parent node
		if not enemy is Enemy:
			continue
		if not enemy.alive:
			continue
		
		enemy.update_path()

"""Checks whether a tower placed at a certain position would outright prevent pathfinding."""
# NOTE: Also automatically returns false if an enemy is inside that tile since that would also technically invalidate the path.
func is_tower_position_valid(tower_position: Vector2i):
	# If it's off the map, then we should deny it
	if not test_grid.is_in_boundsv(tower_position):
		return false
	if test_grid.is_point_solid(tower_position):
		return false
	
	test_grid.set_point_solid(tower_position, true)
	
	if not maps_parent or not enemy_parent:
		await get_needed_nodes()
	
	for enemy in enemy_parent.get_children():
		if not enemy is Enemy:
			continue
		if not enemy.alive:
			continue
		
		var starting_tile: Vector2i = maps_parent.get_nearest_tile(enemy.global_position)
		if not test_grid.is_in_boundsv(starting_tile):
			continue
		var test_path = test_grid.get_point_path(starting_tile, path_end_cell)
		if not len(test_path) > 0:
			test_grid.set_point_solid(tower_position, false)
			return false
	
	# Test the default path as well
	var test_path = test_grid.get_point_path(path_start_cell, path_end_cell)
	if not len(test_path) > 0:
		test_grid.set_point_solid(tower_position, false)
		return false
	
	test_grid.set_point_solid(tower_position, false)
	return true

func get_generic_path():
	#BB: should we have a less expensive option?
	return path.duplicate()

func get_unique_path(starting_cell: Vector2i, complain_callback = null):
	#BB: should we have a less expensive option?
	return astar_grid.get_point_path(starting_cell, path_end_cell)

func disable_tile(tile_position: Vector2i):
	# NOTE: Solid = true means non-navigable
	# NOTE: We don't want to run update() since that resets tile data
	astar_grid.set_point_solid(tile_position, true)
	test_grid.set_point_solid(tile_position, true)
	update_path()

func enable_tile(tile_position: Vector2i):
	# NOTE: Solid = true means non-navigable
	# NOTE: We don't want to run update() since that resets tile data
	astar_grid.set_point_solid(tile_position, false)
	test_grid.set_point_solid(tile_position, false)
	update_path()

"""Gets the two nodes we need for logic"""
func get_needed_nodes():
	var scene_root: Window = Engine.get_main_loop().root
	if not scene_root.is_node_ready():
		# Wait for the scenetree to get set up.
		await scene_root.ready
	
	# I have to do shenanigans here because this is a disconnected script and not a Node2D
	# BB: Should we just suck it up and make this a node?
	enemy_parent = scene_root.get_node("/root/Main/Mobs")
	maps_parent = scene_root.get_node("/root/Main/Maps")
