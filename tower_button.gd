class_name TowerButton
extends Button

var cost: int
var price_tag: Label = Label.new()
var button_size: Vector2i = Vector2i(96, 96)
#var price_tag_offset: Vector2

func _init(texture: Texture, tower_type: GDScript, pos: Vector2, price_tag_offset: Vector2):
	# Set up positioning etc. for a 48x32 texture (standard for our towers)
	icon = texture
	expand_icon = true
	size = button_size
	icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toggle_mode = true
	position = pos
	
	cost = tower_type.new(Vector2i.ZERO).cost
	price_tag.position = size - price_tag_offset
	price_tag.set_text(str(cost))
	add_child(price_tag)

func _process(_delta):
	if $"/root/Main/UserInterface".money < cost:
		self_modulate = Color(1, 0, 0, 0.5)
		disabled = true
	else:
		self_modulate = Color(1, 1, 1, 1)
		disabled = false
