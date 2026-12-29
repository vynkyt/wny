extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	ResourceLoader.load_threaded_request("res://scenes/intro.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
func _input(event: InputEvent):
	_buttonPressed(event)
	
func _buttonPressed(event: InputEvent):
	if event.is_action_pressed("continue"):
		get_tree().change_scene_to_file("res://scenes/intro.tscn")
