extends Node2D

const LANES = [90, 135, 180]
const DASH_SPEED = 1500.0

var current_lane = 1
var tween
var home_x


func _ready():
	go_to_lane(1)
	home_x = position.x


func go_to_lane(lane_index):
	current_lane = lane_index
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "position:y", LANES[lane_index], 0.1)

func scratch(distance, on_hit = null):
	var duration = max(distance / DASH_SPEED, 0.1)
	var scratch_tween = create_tween()
	scratch_tween.tween_property(self, "position:x", home_x + distance, duration)
	if on_hit != null:
		scratch_tween.tween_callback(on_hit)
	scratch_tween.tween_property(self, "position:x", home_x, 0.12)
