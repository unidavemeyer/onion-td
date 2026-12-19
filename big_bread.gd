class_name BigBread
extends Enemy

func var_setup():
	self.speed = 15
	self.max_hp = 6
	self.hp = max_hp
	self.radius = 10
	self.frames = preload("res://assets/big_bread.tres")
	self.point_cost = Constants.big_bread_points
	self.bounty = Constants.big_bread_bounty
	
func die():
	if alive:
		for i in range(0,3):
			var slice = BreadSlice.new()
			get_parent().add_child(slice)
			slice.global_position = Vector2(global_position.x + 10 * (i - 1), global_position.y)
			slice.path = path.duplicate()
		super.die()
