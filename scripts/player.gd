extends Node2D

const LANES = [90, 135, 180]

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


func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			go_to_lane(0)
		elif event.keycode == KEY_2:
			go_to_lane(1)
		elif event.keycode == KEY_3:
			go_to_lane(2)
		elif event.keycode == KEY_SPACE:
			scratch()
		elif event.keycode == KEY_ENTER:
			scratch(50)


func scratch(distance = 100):
	var scratch_tween = create_tween()
	scratch_tween.tween_property(self, "position:x", home_x + distance, 0.08)
	scratch_tween.tween_property(self, "position:x", home_x, 0.12)
