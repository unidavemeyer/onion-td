class_name Enemy

extends CharacterBody2D

#Generation vars
var point_cost: int

#Health vars
var max_hp: int
#BB: should this be a float?
var hp: int
var death_time: float = 1
var alive: bool = true

#Navigation vars
var speed: int
var path: PackedVector2Array
var moving: bool = false
#Uses ciel to ensure that it's not too small
var reach_deadband: int = 5
var target: Vector2
var direction: Vector2

#Collision_shape vars
var collision_shape: CollisionShape2D
#BB: units unkown (not in docs), probably pixels 
var radius: int
var shape: CircleShape2D

#Sprite vars
var sprite: AnimatedSprite2D
var frames: SpriteFrames

#Money earned for killing
var bounty: int

@onready var maps_parent: Maps = $/root/Main/Maps

func _init():
	#print("enemy_init ran! Whoohoo!")
	var_setup()
	collision_shape_setup()
	sprite_setup()
	
func _ready():
	update_path()

#BB: we might want to refactor this later
func _physics_process(_delta: float):
	if target != null and moving:	
		move()
		
	elif path != null and len(path) > 0:
		advance_path()
	
func move():
	direction = global_position.direction_to(target)
		
	velocity = direction * speed
	move_and_slide()
		
	if global_position.distance_to(target) <= reach_deadband:
		moving = false

func advance_path():
	#Sees if the target we just reached is on the path
	if Vector2(path[0]) == target:
		path.remove_at(0)
	#Sees if there's another target to reach
	if len(path) > 0:
		target = path[0]
		#print(target)
		moving = true
	elif maps_parent.get_nearest_tile(global_position) == Constants.navigation_grid.path_end_cell:
		arrive()

func collision_shape_setup():
	shape = CircleShape2D.new()
	shape.set_radius(radius)
	collision_shape = CollisionShape2D.new()
	collision_shape.shape = shape
	add_child(collision_shape)
	# Sets it as being detectable by towers
	set_collision_layer_value(Constants.enemy_collision_layer, true)
	# Makes sure enemies don't bump into each other but will still collide with towers
	# NOTE: ground_collision_layer is layer 1 and defaults to being enabled for both mask and layer
	set_collision_layer_value(Constants.ground_collision_layer, false)

func sprite_setup():
	sprite = AnimatedSprite2D.new()
	sprite.set_sprite_frames(frames)
	#BB: we're not sure we need pause, but it should prevent animations
	sprite.pause()
	sprite.set_animation("idle")
	add_child(sprite)

func var_setup():
	#Anyone who inherets this should define vars in it
	#BB: can we make it so you're required to have these?
	#BB: should hp automatically be set equal to max_hp?
	pass

func take_damage(damage: DamageParams):
	hp -= damage.hp
	if hp <= 0:
		die()

func die():
	#BB: do towers target dead enemies?
	if alive:
		alive = false
		give_money(bounty)
		collision_shape.queue_free()
		sprite.set_animation("death")
		#BB: can we just stop physics updates?
		#Now it stops once it dies
		moving = false
		path = []
		await get_tree().create_timer(death_time).timeout
		queue_free()

func update_path():
	var nav_grid: NavGrid = Constants.navigation_grid
	if nav_grid.is_ready:
		if path == null:
			# BB: Would we want to move this into get_unique path to simplify this function?
			# We could test in the nav grid whether a path needs to be computed
			path = nav_grid.get_generic_path()
		else:
			var current_cell = maps_parent.get_nearest_tile(global_position)
			path = nav_grid.get_unique_path(current_cell)
			if len(path) > 1:
				if path[0] == maps_parent.get_pixel_position(current_cell):
					# This was causing enemies to run to the center of their current tile before proceeding on.
					# BB: May not deal with edge cases; potentially fragile.
					path.remove_at(0) 
				target = path[0]
			else:
				push_error("Returned path with 1 or less targets!!")
	else:
		# BB: This only runs through the _ready() path. Should we make the navgrid ALWAYS responsible for the enemies?
		await get_tree().create_timer(0.1).timeout
		update_path()
	
func get_path_tiles():
	var maps = get_node("/root/Main/Maps")
	var tiles = []
	for pos in path:
		tiles.append(maps.get_nearest_tile(pos))
	return tiles

func get_predicted_position(seconds: float):
	var remaining_time = seconds
	var segment_start = global_position
	var segment_target = target
	var target_index = 0
	
	# If there is no path then you're almost certainly not moving
	if segment_target == null:
		push_warning("Tried to get predicted path on a stationary target!")
		return global_position
	
	var iteration_failsafe: int = 0
	
	# Keep going until a value is returned
	while iteration_failsafe < len(path) + 2:
		iteration_failsafe += 1
		
		# Get the time it'll take to get to the next target, in pixels
		var segment_length = segment_start.distance_to(segment_target)
		var time_to_target = max(segment_length / speed, 0.001)
		
		if time_to_target > remaining_time:
			# Figure out where in the segment you'd be at the given time
			# NOTE: the type casting exists because Vector2is suck
			return lerp(segment_start as Vector2, segment_target as Vector2, remaining_time / time_to_target)
		else:
			remaining_time -= time_to_target
			segment_start = segment_target
			target_index += 1
			
			# NOTE: Array indices start at [0] for length 1, and len() returns the raw length, so < is the right call here
			if target_index < len(path):
				segment_target = path[target_index]
			else:
				# If this is the end of the path, then the segment start is, in fact, the end point for the enemy, and the predicted end position
				return segment_start
	
	push_warning("get_predicted_position returned early due to the failsafe! Something is wrong!!")
	return global_position

func give_money(money: int):
	$"/root/Main/UserInterface".earn_money(money)
	var label = Label.new()
	#BB: currently transparent. Antialiasing needs to be turned off for it to be opaque.
	#	 We should swtich to a pixelated font.
	label.set_text("+" + str(money))
	label.add_theme_color_override("font_color", Color.GOLD)
	label.add_theme_font_size_override("font_size", 10)
	
	#moving to the center of the enemy
	label.position = label.size - Vector2(radius, radius)
	add_child(label)
	if alive:
		#BB: we might want a label_time instead of using death_time for everything
		await get_tree().create_timer(death_time).timeout
		label.queue_free()

func arrive():
	$"/root/Main/UserInterface".lose_hp(hp)
	var label = Label.new()
	#BB: same problem as give_money
	label.set_text("-" + str(hp))
	label.add_theme_color_override("font_color", Color.RED)
	label.add_theme_font_size_override("font_size", 10)
	queue_free()
