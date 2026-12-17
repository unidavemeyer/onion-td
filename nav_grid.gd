class_name NavGrid
extends RefCounted

var is_ready: bool = false

var cell_size: Vector2i = Vector2i(32, 32)
var pathing_grid: AStarGrid2D = AStarGrid2D.new()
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
	
	#NOTE: AStarGrid2D.update() claims to reset all tile data. I think it may be lying to me, and/or only does so if some property of the grid actually changed. Thus, clear it just to be safe.
	test_grid.clear()
	pathing_grid.clear()
	
	# BB: Should we use set_grid_size here instead of duplicating code? Or is there an ordering thing here?
	self.grid_size = grid_size
	pathing_grid.size = grid_size
	pathing_grid.cell_size = cell_size
	test_grid.size = pathing_grid.size
	test_grid.cell_size = pathing_grid.cell_size
	
	#Makes the pathfinding target the center of each square
	@warning_ignore("integer_division")
	pathing_grid.offset = cell_size / 2
	test_grid.offset = pathing_grid.offset
	
	#Allows it to move diagonally unless it is blocked by two towers
	pathing_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	test_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	pathing_grid.update()
	# BB: Do we need to update this here, during startup when everything else is running? Should we defer this until placing mode is initialized?
	test_grid.update()
	
	update_path()
	is_ready = true

"""Clear all disabled tiles."""
func clear_grid():
	# NOTE: AStarGrid.update() claims to clear all tile data, so I ran that previously. It did NOT clear tile data.
	# NOTE: AStarGrid.clear() PROVABLY resets the grid size to zero. Thus, we must reset the size after.
	
	pathing_grid.clear()
	test_grid.clear()
	
	set_grid_size(self.grid_size)

func set_grid_size(grid_size: Vector2i):
	is_ready = false
	self.grid_size = grid_size
	pathing_grid.size = grid_size
	test_grid.size = pathing_grid.size
	
	#BB: this MIGHT reset all tile data, including impassability. Make sure to do this BEFORE constructing towers
	pathing_grid.update()
	test_grid.update()
	update_path()
	is_ready = true

func update_path():
	#BB: could/should this be async?
	path = pathing_grid.get_point_path(path_start_cell, path_end_cell)
	
	# If we're in the editor, of COURSE we won't be able to get needed nodes and things will break.
	if not Engine.is_editor_hint():
		# NOTE: If we don't await, the function keeps going while get_needed_nodes() is waiting for nodes and throws an error
		await ensure_needed_nodes()
		
		for enemy in enemy_parent.get_children():
			# NOTE: The wave generator is a child of the enemy parent node
			if not enemy is Enemy:
				continue
			if not enemy.alive:
				continue
			
			# BB: Does GDScript have a default convention for naming callbacks? _on_path_changed?
			enemy.update_path()

"""Checks whether a tower placed at a certain position would outright prevent pathfinding."""
# NOTE: Also automatically returns false if an enemy is inside that tile since that would also technically invalidate the path.
func is_tower_cell_valid(tower_cell: Vector2i):
	# If it's off the map, then we should deny it
	if not test_grid.is_in_boundsv(tower_cell):
		return false
	if test_grid.is_point_solid(tower_cell):
		return false
	
	await ensure_needed_nodes()
	
	test_grid.set_point_solid(tower_cell, true)
	var is_position_valid = does_path_exist_from(path_start_cell) and do_all_enemies_have_paths()
	test_grid.set_point_solid(tower_cell, false)
	return is_position_valid

"""Do all enemies have valid paths to the end goal?"""
func do_all_enemies_have_paths():
	for enemy in enemy_parent.get_children():
		if not enemy is Enemy:
			continue
		if not enemy.alive:
			continue
		
		var current_cell: Vector2i = maps_parent.get_nearest_cell(enemy.global_position)
		if not does_path_exist_from(current_cell):
			return false
	
	# Otherwise, all enemies have passed and we should return true
	return true

"""
Checks to see if there's a valid path from the given position to the end goal.
Does not work for generic path testing due to the out-of-bounds check.
BB: Should we find a way to fix that?
"""
func does_path_exist_from(start_cell: Vector2i):
	# If the path starts out of bounds, the following must be true:
	# - This must be an individual enemy path (generic path starts on a specific tile)
	# - Thus, the generic path should have run and passed
	# - Thus, an out-of-bounds enemy has a valid path to the finish line if it enters the map through the starting path
	if not test_grid.is_in_boundsv(start_cell):
		return true
	
	var test_path = test_grid.get_point_path(start_cell, path_end_cell)
	
	return len(test_path) >= 1

func get_generic_path():
	#BB: should we have a less expensive option?
	return path.duplicate()

func get_unique_path(starting_cell: Vector2i):
	#BB: should we have a less expensive option?
	return pathing_grid.get_point_path(starting_cell, path_end_cell)

func disable_cell(cell_position: Vector2i):
	# NOTE: Solid = true means non-navigable
	# NOTE: We don't want to run update() since that resets tile data
	pathing_grid.set_point_solid(cell_position, true)
	test_grid.set_point_solid(cell_position, true)
	update_path()

func enable_cell(cell_position: Vector2i):
	# NOTE: Solid = true means non-navigable
	# NOTE: We don't want to run update() since that resets tile data
	pathing_grid.set_point_solid(cell_position, false)
	test_grid.set_point_solid(cell_position, false)
	update_path()

"""Ensures we have the two nodes we need for logic"""
func ensure_needed_nodes():
	# I have to do shenanigans here because this is a disconnected script and not a Node2D
	# BB: Should we just suck it up and make this a node?
	var scene_root: Window = Engine.get_main_loop().root
	if not scene_root.is_node_ready():
		# Wait for the scenetree to get set up.
		await scene_root.ready
	
	enemy_parent = scene_root.get_node("/root/Main/Mobs")
	maps_parent = scene_root.get_node("/root/Main/Maps")
