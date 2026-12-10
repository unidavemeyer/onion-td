class_name LayerCake
extends Enemy

var tall: bool = true
var l1_shorten_bounty: int = 1

func var_setup():
	self.speed = 20
	self.max_hp = 8
	self.hp = max_hp
	self.radius = 10
	self.frames = preload("res://assets/chocolate_cake.tres")
	self.point_cost = 1
	self.bounty = 2

func take_damage(damage: DamageParams):
	super(damage)
	if hp < max_hp / 2 and tall:
		speed = 30
		tall = false
		sprite.set_animation("idle_short")
		give_money(l1_shorten_bounty)
