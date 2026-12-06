extends Node2D

const LANES = [90, 135, 180]
const DASH_SPEED = 1500.0
const JUMP_HEIGHT = 40.0

var current_lane = 1
var tween
var home_x
var attack_tween
var pending_hit = null

@onready var sprite = $Sprite2D


func _ready():
	go_to_lane(1)
	home_x = position.x


func go_to_lane(lane_index):
	current_lane = lane_index
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "position:y", LANES[lane_index], 0.1)

func start_attack(on_hit):
	if attack_tween:
		attack_tween.kill()
	land_hit()
	pending_hit = on_hit
	sprite.position.y = 0.0
	attack_tween = create_tween()


func land_hit():
	var hit = pending_hit
	pending_hit = null
	if hit != null and hit.is_valid():
		hit.call()

func scratch(distance, on_hit = null):
	start_attack(on_hit)
	var duration = max(distance / DASH_SPEED, 0.1)
	attack_tween.tween_property(self, "position:x", home_x + distance, duration)
	attack_tween.tween_callback(land_hit)
	attack_tween.tween_property(self, "position:x", home_x, 0.12)


func pounce(distance, on_hit = null):
	start_attack(on_hit)
	var air_time = max(distance / DASH_SPEED, 0.35)
	attack_tween.set_parallel(true)
	attack_tween.tween_property(self, "position:x", home_x + distance, air_time).set_delay(0.1)
	attack_tween.tween_property(sprite, "position:y", -JUMP_HEIGHT, air_time / 2).set_delay(0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	attack_tween.tween_property(sprite, "position:y", 0.0, air_time / 2).set_delay(0.1 + air_time / 2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	attack_tween.chain().tween_callback(land_hit)
	attack_tween.chain().tween_property(self, "position:x", home_x, 0.12)
