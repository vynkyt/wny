extends Node


@onready var intro_1: AnimatedSprite2D = $intro1
@onready var intro_2: VideoStreamPlayer = $intro2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_show_panels()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func _show_panels():
	var tween := create_tween()
	
	tween.tween_property(intro_1, "modulate:a", 1.0, 0.85)
	tween.tween_callback(intro_1.play)
	tween.tween_interval(4)
	tween.tween_property(intro_1, "modulate:a", 0.0, 0.5)

	tween.tween_property(intro_2, "modulate:a", 1.0, 0.85)
	tween.tween_callback(intro_2.play)
	tween.tween_interval(4.5)
	tween.tween_property(intro_2, "modulate:a", 0.0, 0.5)
	# idk why the tweens for intro2 dont work when i ald set modulation alpha = 0...
	
	tween.tween_callback(_go_home)
	
func _go_home():
	get_tree().change_scene_to_file("res://scenes/home.tscn")
