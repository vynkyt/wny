extends Node

@onready var level_1: TextureButton = $Level1
@onready var level_2: TextureButton = $Level2
@onready var level_3: TextureButton = $Level3
@onready var level_4: TextureButton = $Level4

@onready var estrella: TextureButton = $estrella
@onready var estrella_log: RichTextLabel = $estrella_log
@onready var glow: TextureRect = $glow
@onready var glow_pc: RichTextLabel = $glow_pc
@onready var expression: TextureRect = $expression
const DEFAULT_EXP = preload("uid://7fv0qxm7jt77")
const SURPRISE = preload("uid://b042omwfngt2a")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	level_1.pressed.connect(_pressed.bind(1))
	level_2.pressed.connect(_pressed.bind(2))
	level_3.pressed.connect(_pressed.bind(3))
	level_4.pressed.connect(_pressed.bind(4))
	#level_1.mouse_entered.connect(_hovered.bind(1))
	#level_1.mouse_exited.connect(_no_hover)
	
	estrella.pressed.connect(_pressed.bind(estrella))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func _pressed(level):
	match level:
		1:
			get_tree().change_scene_to_file("res://scenes/level1.tscn")
		2:
			estrella_log.text = "currently unavailable ♪"
			var tween = create_tween()
			tween.tween_interval(0.5)
			tween.tween_property(estrella_log, "modulate:a", 0.0, 0.5)
			await tween.finished
			
			var tween3 = create_tween().set_parallel()
			estrella_log.text = "click on a star ♪"
			tween3.tween_property(estrella_log, "modulate:a", 1.0, 0.55)
			#get_tree().change_scene_to_file("res://scenes/level2.tscn")
		3:
			estrella_log.text = "currently unavailable ♪"
			var tween = create_tween()
			tween.tween_interval(0.5)
			tween.tween_property(estrella_log, "modulate:a", 0.0, 0.5)
			await tween.finished
			
			var tween3 = create_tween().set_parallel()
			estrella_log.text = "click on a star ♪"
			tween3.tween_property(estrella_log, "modulate:a", 1.0, 0.55)
			#get_tree().change_scene_to_file("res://scenes/level3.tscn")
		4:
			estrella_log.text = "currently unavailable ♪"
			var tween = create_tween()
			tween.tween_interval(0.5)
			tween.tween_property(estrella_log, "modulate:a", 0.0, 0.5)
			await tween.finished
			
			var tween3 = create_tween().set_parallel()
			estrella_log.text = "click on a star ♪"
			tween3.tween_property(estrella_log, "modulate:a", 1.0, 0.55)
			#get_tree().change_scene_to_file("res://scenes/level4.tscn")
		estrella:
			expression.texture = SURPRISE
			var tween = create_tween().set_parallel()
			tween.tween_property(glow, "modulate:a", 1.0, 0.5)
			tween.tween_property(glow_pc, "modulate:a", 1.0, 0.5)
			
			var tween1 = create_tween()
			estrella_log.text = "!!"
			tween1.tween_property(estrella_log, "modulate:a", 1.0, 0.5)
			tween1.tween_interval(1)
			tween1.tween_property(estrella_log, "modulate:a", 0.0, 0.5)
			await tween1.finished
			
			var tween2 = create_tween()
			estrella_log.text = "how did you know...?"
			tween2.tween_property(estrella_log, "modulate:a", 1.0, 0.55)
			tween2.tween_interval(1.5)
			tween2.tween_property(estrella_log, "modulate:a", 0.0, 0.5)
			await tween2.finished
			
			expression.texture = DEFAULT_EXP
			var tween3 = create_tween().set_parallel()
			estrella_log.text = "click on a star ♪"
			tween3.tween_property(estrella_log, "modulate:a", 1.0, 0.55)
			tween3.tween_property(glow, "modulate:a", 0.0, 0.5)
			tween3.tween_property(glow_pc, "modulate:a", 0.0, 0.5)
			
#func _hovered(level):
#	match level:
#		1:
#			var tween = create_tween()
#			tween.tween_property(estrella_log, "modulate:a", 0.0, 0.5)
#			estrella_log.text = "chapter 1: ditsy"
#			tween.tween_property(estrella_log, "modulate:a", 1.0, 0.5)
#
#func _no_hover():
#		var tween = create_tween()
#		tween.tween_property(estrella_log, "modulate:a", 0.0, 0.5)
#		estrella_log.text = "click on a star ♪"
#		tween.tween_property(estrella_log, "modulate:a", 1.0, 0.5)
			
