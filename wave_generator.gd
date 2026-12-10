class_name WaveGenerator
# BB: Should this even be a node? Or should it be a disconnected script to match NavGrid?
extends RefCounted

var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var wave: Array[Enemy] = []
#BB: can we refernce just the classes or just constructers instead of instances?
var enemies: Array[Enemy] = [BreadSlice.new(), FastEnemy.new()]

var spawning_delay: float = 0.5

var enemy_parent: Node2D
var maps_parent: Maps

var spawn_cell = Vector2i(0, 0)

func _init():
	rng.set_seed(42)

func generate_wave(points: int):
	await ensure_needed_nodes()
	
	while points > 0:
		var enemy = enemies[rng.randi_range(0, len(enemies)-1)]
		enemy.global_position = maps_parent.get_pixel_position(spawn_cell)
		#BB: if this turns out to be expensive when we have more enemies, perhaps ordering all
			#enemies in terms of value and having it check one earlier in the list upon a fail
			#would be more efficient (or remove the if)
		if enemy.point_cost <= points:
			wave.append(enemy.duplicate())
			points -= enemy.point_cost
	
	summon_wave()

func summon_wave():
	# NOTE: this also guards us against trying to initiate wave summoning without needed nodes by ensuring generate_wave has been run
	if len(wave) < 1:
		push_error("Tried to summon a nonexistent wave!")
		return
	
	for enemy in wave:
		#call_deferred makes the debugger less angry
		enemy_parent.add_child.call_deferred(enemy)
		await Engine.get_main_loop().create_timer(spawning_delay).timeout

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
