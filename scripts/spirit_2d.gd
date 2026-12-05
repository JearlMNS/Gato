extends Node2D

signal reached_cat

const HIT_X = 60

var word = ""
var speed = 50.0


func _ready():
	add_to_group("spirits")
	word = $Label.text



func set_word(new_word):
	word = new_word
	$Label.text = word
	
func _process(delta):
	position.x -= speed * delta
	if position.x <= HIT_X:
		reached_cat.emit()
		remove_from_group("spirits")
		queue_free()


func defeat():
	remove_from_group("spirits")
	set_process(false)
	var fade = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.2)
	fade.tween_callback(queue_free)
