extends Node

@onready var level_1: TextureButton = $MarginContainer/Level1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	level_1.pressed.connect(_level_pressed.bind(1))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func _level_pressed(level):
	match level:
		1:
			get_tree().change_scene_to_file("res://scenes/level1.tscn")
			
