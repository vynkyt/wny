extends Node

# art panels for intro n outro
const HULI_BEFORE = preload("uid://s08liepodvv4")
const HULI_AFTER = preload("uid://camc58g8brcuw")
const DITSY_BEFORE = preload("uid://dbhmai08hxgq6")
const DITSY_AFTER = preload("uid://bolgjm4dblhpl")
const GIRL_BEFORE = preload("uid://bxtv3sjhcfaee")
const GIRL_AFTER = preload("uid://4uhj4gfbtfxs")

@onready var ditsy: TextureRect = $"."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _panel_tween():
	match scene_file_path:
		"res://scenes/level1.tscn":
			var tween = create_tween()
			tween.tween_property(ditsy, "modulate:a", 1.0, 0.5)
			
