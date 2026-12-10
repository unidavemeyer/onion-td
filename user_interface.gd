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

enum PlacementState {
	IDLE,
	PLACING
}

var placement_state: PlacementState = PlacementState.IDLE

var tower_dict: Dictionary = {
	# NOTE: The parentheses are to prevent the keys from being turned into StringNames
	(SoupTower): load("res://assets/soup_pot_button.tres"),
	(PepperTower): load("res://assets/pepper_shaker_button.tres")
}

var preview_sprite: AnimatedSprite2D = AnimatedSprite2D.new()
var sprite_offset: Vector2 = Vector2(0, 0)



# --- Setup functions for the UI ---

func _ready() -> void:
	# Make sure the buttons don't overlap
	var button_offset = Vector2(0, 25)
	
	# NOTE: Unlike Python, I can't just say "for key, value in dictionary"
	for tower in tower_dict:
		var button = create_button(tower_dict[tower], tower)
		button.position += button_offset
		add_child(button)
		buttons.append(button)
		var price_tag = Label.new()
		price_tag.position = button_offset + button.size - price_tag_offset
		price_tag.set_text(str(tower.new(Vector2i.ZERO).cost))
		add_child(price_tag)
		button_offset += Vector2(96, 0)
	
	# Needs to be a child of the tower parent, because the camera zoom doesn't apply to the CanvasLayer and thus we encounter sizing and space problems
	tower_parent.add_child(preview_sprite)
	# Should only be visible when in the Placing state. Having one static preview sprite saves resources creating it every time, and there isn't a clear reason not to.
	preview_sprite.hide()
	# Make it transparent
	preview_sprite.self_modulate.a = 0.5
	
	update_money()
	add_child(money_display)

func create_button(texture: Texture, tower_type: GDScript) -> Button:
	var button: Button = Button.new()
	
	# Set up positioning etc. for a 48x32 texture (standard for our towers)
	button.icon = texture
	button.expand_icon = true
	button.size = Vector2i(96, 96)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.toggle_mode = true
	button.button_group = button_group
	# .bind() returns a copy of the callable with arguments pre-attached.
	button.pressed.connect(set_state.bind(PlacementState.PLACING, tower_type))
	
	return button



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
	var tile_valid = await Constants.navigation_grid.is_tower_position_valid(mouse_tile)
	
	#If the tile is valid, checking for affordability
	if tile_valid && selected_tower is GDScript:
		tile_valid = money > selected_tower.new(Vector2i.ZERO).cost
		
	# Give users an indicator on whether the tile is valid
	if tile_valid:
		preview_sprite.self_modulate = Color(0, 1, 0, 0.5)
	else:
		preview_sprite.self_modulate = Color(1, 0, 0, 0.5)
	preview_sprite.global_position = maps_parent.get_pixel_position(mouse_tile) + sprite_offset

func place_tower() -> void:
	if not selected_tower is GDScript:
		push_error("Attempted to place tower without a valid tower selected!")
	
	var mouse_tile: Vector2i = maps_parent.get_hovered_tile()
	
	if await Constants.navigation_grid.is_tower_position_valid(mouse_tile):
		var tower: Tower = selected_tower.new(mouse_tile)
		if tower.cost <= money:
			tower_parent.add_child(tower)
			spend_money(tower.cost)

func update_money():
	money_display.set_text("Money: " + str(money))

func spend_money(cost: int):
	money -= cost
	update_money()
	
func earn_money(cost: int):
	money += cost
	update_money()
