# Needs to be a tool script so it can be accessed by other tool scripts (game_map needs navigation_grid).
# NOTE: Be careful that any scripts instantiated here don't try to access unready nodes while in the editor.
# BB: Should we look for a better way to do this? Does one even exist?
@tool

class_name Constants
extends RefCounted

static var ground_collision_layer: int = 1
static var enemy_collision_layer: int = 2

static var navigation_grid: NavGrid = NavGrid.new()
static var wave_generator: WaveGenerator = WaveGenerator.new()

#Tower costs
static var soup_tower_cost: int = 4
static var pepper_tower_cost: int = 4

#Enemy bounties
static var bread_slice_bounty: int = 1
static var fast_enemy_bounty: int = 1
static var super_speedy_bounty: int = 3
static var big_bread_bounty: int = 3
static var layer_cake_bounty: int = 2
static var layer_cake_shorten_bounty: int = 1

#Enemy generation costs
static var bread_slice_points: int = 1
static var fast_enemy_points: int = 1
static var super_speedy_points: int = 2
static var big_bread_points: int = 3
static var layer_cake_points: int = 2
