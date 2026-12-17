class_name TowerButton
extends Button

var cost: int
var price_tag: Label = Label.new()
var button_size: Vector2i = Vector2i(96, 96)

func _init(towerVars: Dictionary, pos: Vector2, price_tag_offset: Vector2):
	#Set up positioning etc. for a 48x32 texture (standard for our towers)
	icon = towerVars["asset"]
	expand_icon = true
	size = button_size
	icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toggle_mode = true
	position = pos
	
	cost = towerVars["cost"]
	#Reminder: position is relative to the button
	price_tag.position = size - price_tag_offset
	price_tag.set_text(str(cost))
	add_child(price_tag)

func _process(_delta):
	#BB: may want something more efficient than a constant update. Edge trigger?
	if $"/root/Main/UserInterface".money < cost:
		modulate = Color(1, 0, 0, 1)
		disabled = true
	else:
		modulate = Color(1, 1, 1, 1)
		disabled = false
