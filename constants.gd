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
