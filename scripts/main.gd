extends Node2D


var forest_words: Array[String] = ["moon", "rain", "leaf", "wind", "fern", "moss",
	"dew", "owl", "bud", "sun", "star", "pond",
	"cloud", "hill", "bird", "seed", "glow", "tree"]


const SPIRIT_SCENE = preload("res://scenes/spirit_2d.tscn")
const LANES = [90, 135, 180]
const SPAWN_X = 500

var locked_spirit = null
var typed_count = 0
const CLOSE_DISTANCE = 120
const CONTACT_GAP = 32

var max_health = 100.0
var damage_per_spirit = 10.0
var regen_per_second = 2.0
var regen_delay = 3.0
var words_to_clear = 15

var health = 100.0
var regen_timer = 0.0
var game_over = false
var words_finished = 0

@onready var message_label = $MessageLabel

@onready var health_bar = $HealthBar


func _input(event):
	if game_over:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ENTER:
			get_tree().reload_current_scene()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.unicode == 0:
			return
		var letter = char(event.unicode).to_lower()
		if locked_spirit != null and not is_instance_valid(locked_spirit):
			locked_spirit = null
		if locked_spirit == null:
			try_lock_on(letter)
		else:
			check_letter(letter)


func try_lock_on(letter):
	var best = null
	for spirit in get_tree().get_nodes_in_group("spirits"):
		if spirit.word.begins_with(letter):
			if best == null or spirit.position.x < best.position.x:
				best = spirit
	if best != null:
		locked_spirit = best
		typed_count = 1
		print("locked onto: ", best.word)
  

func check_letter(letter):
	var next_letter = locked_spirit.word[typed_count]
	if letter == next_letter:
		typed_count += 1
		print("correct: ", typed_count, "/", locked_spirit.word.length())
		if typed_count == locked_spirit.word.length():
			finish_word()


func finish_word():
	var spirit = locked_spirit
	locked_spirit = null
	typed_count = 0

	var lane = LANES.find(roundi(spirit.position.y))
	if lane == -1:
		print("lane not found for y = ", spirit.position.y)
	else:
		$Player.go_to_lane(lane)
	spirit.remove_from_group("spirits")
	spirit.set_process(false)

	var distance = max(spirit.position.x - $Player.home_x - CONTACT_GAP, 0.0)
	$Player.pounce(distance, spirit.defeat)
	var attacks = [$Player.scratch, $Player.pounce]
	var attack = attacks.pick_random()
	attack.call(distance, spirit.defeat)



func _on_spawn_timer_timeout():
	spawn_spirit()


func pick_word():
	var used_letters = []
	for spirit in get_tree().get_nodes_in_group("spirits"):
		used_letters.append(spirit.word[0])

	var options = []
	for w in forest_words:
		if not used_letters.has(w[0]):
			options.append(w)

	if options.is_empty():
		return forest_words.pick_random()
	return options.pick_random()



func spawn_spirit():
	var new_word = pick_word()
	var spirit = SPIRIT_SCENE.instantiate()
	spirit.position = Vector2(SPAWN_X, LANES.pick_random())
	add_child(spirit)
	spirit.z_index = 100
	spirit.reached_cat.connect(_on_spirit_reached_cat)
	spirit.set_word(new_word)

func _ready():
	health = max_health
	health_bar.max_value = max_health
	update_health_bar()


func update_health_bar():
	health_bar.value = health

func take_damage():
	if game_over:
		return
	health = max(health - damage_per_spirit, 0.0)
	regen_timer = regen_delay
	update_health_bar()
	if health <= 0.0:
		lose()

func _process(delta):
	if game_over:
		return
	if regen_timer > 0.0:
		regen_timer -= delta
	elif health < max_health:
		health = min(health + regen_per_second * delta, max_health)
		update_health_bar()

func _on_spirit_reached_cat():
	take_damage()


func lose():
	game_over = true
	$SpawnTimer.stop()
	for spirit in get_tree().get_nodes_in_group("spirits"):
		spirit.set_process(false)
	message_label.text = "game over - press Enter"


func win():
	game_over = true
	$SpawnTimer.stop()
	for spirit in get_tree().get_nodes_in_group("spirits"):
		spirit.defeat()
	message_label.text = "level clear - press Enter"
