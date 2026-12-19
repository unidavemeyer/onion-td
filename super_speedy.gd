class_name SuperSpeedy
extends Enemy

var stopped: bool = false

func var_setup():
	self.speed = 75
	self.max_hp = 3
	self.hp = max_hp
	self.radius = 10
	self.frames = preload("res://assets/speedy_mint.tres")
	self.point_cost = Constants.super_speedy_points
	self.bounty = Constants.super_speedy_bounty

#BB: might be a little fragile, but it works for now
func advance_path():
	if !stopped:
		super()
		#BB: we may want to avoid using != on a vector
		if direction != global_position.direction_to(target):
			sprite.set_animation("idle")
			moving = false
			stopped = true
			await get_tree().create_timer(0.75).timeout
			stopped = false
			moving = true
			sprite.set_animation("zoom")
