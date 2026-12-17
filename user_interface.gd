extends CanvasLayer

var buttons: Array[Button] = []
# NOTE: GDScript (the type) means a script, which I can then call .new() on. I'm essentially holding the class itself.
var selected_tower: GDScript
var button_group: ButtonGroup = ButtonGroup.new()

@onready var tower_parent: Node2D = $/root/Main/Towers
@onready var maps_parent: Maps = $/root/Main/Maps

var money: int = 20
var money_display: Label = Label.new()
var price_tag_offset: Vector2 = Vector2(15,25)

var hp: int = 20
var hp_display: Label = Label.new()

enum PlacementState {
	IDLE,
	PLACING,
}

var placement_state: PlacementState = PlacementState.IDLE

var tower_dict: Dictionary = {
	# NOTE: The parentheses are to prevent the keys from being turned into StringNames
	(SoupTower): {
		"asset": load("res://assets/soup_pot_button.tres"), 
		"cost": Constants.soup_tower_cost},
	(PepperTower): {
		"asset": load("res://assets/pepper_shaker_button.tres"), 
		"cost": Constants.pepper_tower_cost},
}

var preview_sprite: AnimatedSprite2D = AnimatedSprite2D.new()
var sprite_offset: Vector2 = Vector2(0, 0)

var button_size: Vector2 = Vector2(96, 96)

const valid_cell_color: Color = Color(0, 1, 0, 0.5)
const invalid_cell_color: Color = Color(1, 0, 0, 0.5)


# --- Setup functions for the UI ---

func _ready() -> void:
	# Make sure the buttons don't overlap
	var button_pos = Vector2i(0, 50)
	
	# NOTE: Unlike Python, I can't just say "for key, value in dictionary"
	for tower in tower_dict:
		var button = TowerButton.new(tower_dict[tower], button_pos, price_tag_offset)
		button.button_group = button_group
		button.pressed.connect(set_state.bind(PlacementState.PLACING, tower))
		add_child(button)
		buttons.append(button)
		button_pos.x += button_size.x
	
	# Needs to be a child of the tower parent, because the camera zoom doesn't apply to the CanvasLayer and thus we encounter sizing and space problems
	tower_parent.add_child(preview_sprite)
	# Should only be visible when in the Placing state. Having one static preview sprite saves resources creating it every time, and there isn't a clear reason not to.
	preview_sprite.hide()
	# Make it transparent
	preview_sprite.self_modulate.a = 0.5
	
	update_money()
	add_child(money_display)
	
	hp_display.position += Vector2(0, 25)
	update_hp()
	add_child(hp_display)


# --- Periodic functions for each state ---

func _process(delta: float) -> void:
	if placement_state == PlacementState.IDLE:
		process_idle()
	if placement_state == PlacementState.PLACING:
		process_placing()

# Currently derelict, but exists for adherence to conventions and for potential future use
func process_idle() -> void:
	pass

func process_placing() -> void:
	# The built-in Godot input event "ui_cancel" defaults to Escape on keyboards and has various other buttons on other devices.
	if Input.is_action_just_released("ui_cancel"):
		# If Escape is pressed, we're changing states, so we probably shouldn't try to do more state stuff. Thus, return.
		set_state(PlacementState.IDLE)
		return
	
	handle_tower_preview()
	
	if Input.is_action_just_released("click"):
		place_tower()



# --- State machine ---

func set_state(state: PlacementState, ...extra_args):
	match state:
		
		PlacementState.IDLE:
			if selected_tower != null:
				selected_tower = null
				
				var current_button: Button = button_group.get_pressed_button()
				if current_button != null:
					current_button.button_pressed = false
				
				preview_sprite.hide()
				preview_sprite.stop()
		
		PlacementState.PLACING:
			var tower = extra_args[0]
			
			# We want the tower to be a class so we can call .new() on it in other functions
			if not tower is GDScript:
				push_error("Tried to start placing with an undefined tower!")
				# NOTE: We don't actually change states here; we intentionally skip the state change at the end.
				return
			else:
				selected_tower = tower
				sprite_offset = tower.sprite_offset
				
				preview_sprite.sprite_frames = load(tower.sprite_path)
				preview_sprite.play("idle")
				preview_sprite.pause()
				preview_sprite.show()
	
	# Once everything's done, set the state
	placement_state = state



# --- Tower placement ---

func handle_tower_preview() -> void:
	var mouse_tile = maps_parent.get_hovered_tile()
	var tile_valid = await Constants.navigation_grid.is_tower_cell_valid(mouse_tile)
	
	#If the tile is valid, checking for affordability
	if tile_valid && selected_tower is GDScript:
		tile_valid = money >= tower_dict[selected_tower]["cost"]
		
	# Give users an indicator on whether the tile is valid
	if tile_valid:
		preview_sprite.self_modulate = valid_cell_color
	else:
		preview_sprite.self_modulate = invalid_cell_color
	preview_sprite.global_position = maps_parent.get_pixel_position(mouse_tile) + sprite_offset

func place_tower() -> void:
	if not selected_tower is GDScript:
		push_error("Attempted to place tower without a valid tower selected!")
		return
	
	var mouse_tile: Vector2i = maps_parent.get_hovered_tile()
	
	if await Constants.navigation_grid.is_tower_cell_valid(mouse_tile):
		var cost = tower_dict[selected_tower]["cost"]
		if cost <= money:
			var tower: Tower = selected_tower.new(mouse_tile)
			tower_parent.add_child(tower)
			spend_money(cost)

#Money functions
func update_money():
	money_display.set_text("Money: " + str(money))

func spend_money(cost: int):
	money -= cost
	update_money()
	
func earn_money(cost: int):
	money += cost
	update_money()

#HP functions
func update_hp():
	hp_display.set_text("HP: " + str(hp))
	
func lose_hp(damage: int):
	print("Lost HP! Oh no!")
	hp -= damage
	if hp <=0:
		hp = 0
		update_hp()
		die()
	update_hp()
	
#Not sure if this will be used, but it could be interesting
func gain_hp(health: int):
	hp += health
	update_money()
	
#Insert death effect here
func die():
	print("Whoops, you're dead!")
