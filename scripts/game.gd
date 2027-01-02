extends Node2D

var screen_size : Vector2
var vw : float
var vh : float

var sensitivity := 1.8
var cursor_x := 640.0

var total_notes : int
var score := 0
var raw_s := 0.0
var text_s := ""
var combo := 0

var level_start := false
var level_done := false
var last_beat := 0.0

# art panels for intro n outro
const HULI_BEFORE = preload("uid://s08liepodvv4")
const HULI_AFTER = preload("uid://camc58g8brcuw")
const DITSY_BEFORE = preload("uid://dbhmai08hxgq6")
const DITSY_AFTER = preload("uid://bolgjm4dblhpl")
const GIRL_BEFORE = preload("uid://bxtv3sjhcfaee")
const GIRL_AFTER = preload("uid://4uhj4gfbtfxs")
@onready var panel: TextureRect = $panel
@onready var fadebg: TextureRect = $fadebg

var notes = [
	[],
	[],
	[],
	[],
	[],
	[]
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	screen_size = get_viewport_rect().size
	vw = screen_size.x
	vh = screen_size.y
	
	await _panel_in()
	if level_start:
		$conductor.play()
		_load_chart()
		
func _lanes_empty():
	for lane in notes:
		if not lane.is_empty():
			return false
	return true
	
# now i need to make sure the panel finishes tweening out before the music can start? but it's autoplay aa
# wait but if i check root path in ready bc i hv separate scenes then i dont need panel in to switch textures cuz theyre diff scenes?
# idk guess its redundant but I CAN FIX IT later
# there's probably a better way to check which lvl it is w/o duping scenes and checking path but.
	
func _panel_in():
	match scene_file_path:
		"res://scenes/level1.tscn":
			var tween = create_tween()
			panel.texture = DITSY_BEFORE
			tween.tween_property(panel, "modulate:a", 1.0, 0.5)
			tween.tween_interval(0.5)
			tween.tween_property(panel, "modulate:a", 0.0, 0.5)
			await tween.finished
		"res://scenes/level2.tscn":
			var tween = create_tween()
			panel.texture = HULI_BEFORE
			tween.tween_property(panel, "modulate:a", 1.0, 0.5)
			tween.tween_interval(0.5)
			tween.tween_property(panel, "modulate:a", 0.0, 0.5)
			await tween.finished
		"res://scenes/level3.tscn":
			var tween = create_tween()
			panel.texture = GIRL_BEFORE
			tween.tween_property(panel, "modulate:a", 1.0, 0.5)
			tween.tween_interval(0.5)
			tween.tween_property(panel, "modulate:a", 0.0, 0.5)
			await tween.finished
	var tweenbg = create_tween()
	tweenbg.tween_property(fadebg, "modulate:a", 0.0, 0.5)
	level_start = true

func _panel_out():
	match scene_file_path:
		"res://scenes/level1.tscn":
			var tween = create_tween()
			panel.texture = DITSY_AFTER
			tween.tween_property(panel, "modulate:a", 1.0, 0.5)
			tween.tween_interval(1)
			tween.tween_property(panel, "modulate:a", 0.0, 0.5)
			await tween.finished
		"res://scenes/level2.tscn":
			var tween = create_tween()
			panel.texture = HULI_AFTER
			tween.tween_property(panel, "modulate:a", 1.0, 0.5)
			tween.tween_interval(1)
			tween.tween_property(panel, "modulate:a", 0.0, 0.5)
			await tween.finished
		"res://scenes/level3.tscn":
			var tween = create_tween()
			panel.texture = GIRL_AFTER
			tween.tween_property(panel, "modulate:a", 1.0, 0.5)
			tween.tween_interval(1)
			tween.tween_property(panel, "modulate:a", 0.0, 0.5)
			await tween.finished

	
# Called every frame. 'delta' is the elapsed time since the previous frame.
#ok so hold notes should be in process so it can const check if it's held down
# ok rn all hold notes will end in a bad res cuz that's the closest end n it will always reach bad before good so
# what if i change it all to >= so it reaches perfect before bad first bc it reads from the end to addition
# and if released sooner then miss?
# ok im gonna try removing the entire p/g/n/b/m logic from process and only leave miss just like tap
# so it doesnt check so constantly that bad recahes first every time so it can only check if it goes way past the end or way early
func _process(_delta: float) -> void:
	queue_redraw()
	
	for i in 6:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			var beat = note["beat"]
			var diff = $conductor.beat - beat
			var end_hold = beat + note["duration"]
			var hold_diff = $conductor.beat - end_hold
			if note["type"] == "hold" and note["holding"]:
				if hold_diff >= 0.5: # my bad for tap is 0.17 so i might change this ltr
					lane.pop_front()
					text_s = "MISS"
					estrella_cursor.texture = MISS
					combo = 0
				else:
					break
			elif diff > 0.17:
				lane.pop_front()
				text_s = "MISS"
				estrella_cursor.texture = MISS
				combo = 0
			else:
				break
	_cursor_move()
	
	if level_start and _lanes_empty() and $conductor.beat >= last_beat:
		level_done = true
		_panel_out()
		

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# so for draw func i need perspective so i need the start of line to be from top so all y = 0
# but x is variable bc it starts from let's say ok wait i want 6 lanes right so that means if i do a for loop
# over oh i need over 7 bc | 1 | 2 | 3 | 4 | 5 | 6 | 7 lines so ok maybe i need a function to change the x
# math for x is vw * i/6.0 but as distance inc --> 
# ok apparently ive been suffering for no reason and there's this thing called lerp() that can help me calculate the 
# dist. bwt. two end points n in this case since each line has 2 x's i.e the x on top and x at the bottom, it can calc
# all the x in between
# ok wait nvm i just realised i need the distance so i need another function to calc distance smoothly??
# ok i can do ok since my horizon is 0 so y/vh is the vertical dist.

func _load_chart():
	var chart = FileAccess.open('res://charts/yay.json', FileAccess.READ).get_as_text()
	var data = JSON.parse_string(chart)
	total_notes = data.size()
	
	for note in data:
		var lane = int(note["midi"]) % 6
		var type : String = note.get("type", "normal")
		var note_end = float(note["time"] + note["duration"])
		if note_end > last_beat:
			last_beat = note_end
	
		notes[lane].append({
		"beat": note["time"],
		"duration": note["duration"],
		"midi": note["midi"],
		"type": type,
		"holding": false
		})
			
	
func _pov_x(i: int, y: float):
	
	var start_x := vw / 2.0 + (i - 3) * 5.0
	var end_x := vw * (i / 6.0)
	var final_x = lerp(start_x, end_x, y / vh)
	
	return final_x

# YAY IT WORKS now i need to draw judgement line and make notes follow perspective yikes
# i wanna search how to change thickness of the lines ok its just the next param
# OMG IT WORKSSSSSSSS
func _note_y(beat: float) -> float:
	var ahead = beat - $conductor.beat
	return -17.0 + 617.0 / maxf(1.0 + ahead * 0.6, 0.25)
	
func _draw() -> void:
	for i in 7:
		var start = Vector2(_pov_x(i, 50), 50)
		var mid = Vector2(_pov_x(i, 250), 250)
		var end = Vector2(_pov_x(i, 720), 720)
		draw_polyline_colors(
			PackedVector2Array([end, mid, start]), 
			PackedColorArray([Color("ffffffff"), Color("ffffff96"), Color("ffffff0a")]), 
			2)
		#if i < 4:
		#	var label_pos = Vector2(100 * (i+0.5) + 200, 620 + 30)
		#	draw_string(ThemeDB.fallback_font, label_pos, str(i+1), HORIZONTAL_ALIGNMENT_CENTER)

	var judge_start = Vector2(_pov_x(0, 580), 580)
	var judge_end = Vector2(_pov_x(6, 580), 580)
	draw_line(judge_start, judge_end, Color("ffffffff"), 3.5)
	var judge_start1 = Vector2(_pov_x(0, 630), 630)
	var judge_end1 = Vector2(_pov_x(6, 630), 630)
	draw_line(judge_start1, judge_end1, Color("ffffffff"), 3.5)

	for i in 6:
		for note in notes[i]:
			var beat = note["beat"]
			var start_beat = beat
			var end_beat : float
			if note["type"] == "hold":
				end_beat = beat + note["duration"] 
				if note["holding"]:
					start_beat = maxf(beat, $conductor.beat)
			else:
				start_beat = beat
				end_beat = beat + 0.08
				
			var y = _note_y(start_beat - 0.08)
			#var note_height = 25.0 * (y / vh)
			var y_top = _note_y(end_beat)
			if y_top < 50:
				continue
			var tleft = Vector2(_pov_x(i, y_top), y_top)
			var tright = Vector2(_pov_x(i + 1, y_top), y_top)
			var bleft = Vector2(_pov_x(i, y), y)
			var bright = Vector2(_pov_x(i + 1, y), y)
			
			draw_colored_polygon(PackedVector2Array([tleft, tright, bright, bleft]), Color("ffffffff", 0.8))
			#draw_line(start, end, Color.WHITE, 5)
	
	draw_string(ThemeDB.fallback_font, Vector2(60, 60), "Score: " + str(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("ffffffff"))
	if text_s == "PERFECT":
		draw_string(ThemeDB.fallback_font, Vector2(60, 100), str(text_s), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("35fffeff"))
	elif text_s == "GOOD":
		draw_string(ThemeDB.fallback_font, Vector2(60, 100), str(text_s), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("23ffb1ff"))
	elif text_s == "NORMAL":
		draw_string(ThemeDB.fallback_font, Vector2(60, 100), str(text_s), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("f5ff28ff"))
	elif text_s == "BAD":
		draw_string(ThemeDB.fallback_font, Vector2(60, 100), str(text_s), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("ff1d8cff"))
	elif text_s == "MISS":
		draw_string(ThemeDB.fallback_font, Vector2(60, 100), str(text_s), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("ff7275ff"))
	
	if combo != 0:
		draw_string(ThemeDB.fallback_font, Vector2(60, 140), "Combo: " + str(combo), HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color("81ff00ff"))
# i want the notes to be rectangles instead of lines and i tried increasing its width but YIKES
# anyway i found out abt draw_coloured_polygon() so ima use it
# ok now i need to change this input from 1234 to cursor+z
@onready var estrella_cursor: TextureRect = $estrella_cursor

func _cursor_move() -> void:
	var estrella_mid = estrella_cursor.get_global_rect().size / 2.0
	#var cursor_x = clampf(get_global_mouse_position().x, _pov_x(0, 510), _pov_x(6, 510))
	estrella_cursor.global_position = Vector2(cursor_x, 510) - estrella_mid

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		cursor_x = clampf(cursor_x + event.relative.x * sensitivity, _pov_x(0, 510), _pov_x(6, 510))
	
func _unhandled_key_input(event: InputEvent) -> void:
	var center = estrella_cursor.get_global_rect().get_center().x 
	var _cursor_x = clampf(get_global_mouse_position().x, _pov_x(0, 510), _pov_x(6, 510))
	if event.is_action_pressed("hit"):
		for i in 6:
			if center >= _pov_x(i, 600) and center <= _pov_x(i+1, 600):
				_handle_lane_press(i)
	elif event.is_action_released("hit"):
		for i in 6:
			if center >= _pov_x(i, 600) and center <= _pov_x(i+1, 600):
				_handle_lane_release(i)

	#if event.is_action_pressed("1"):
	#	_handle_lane_press(0)
	#elif event.is_action_pressed("2"):
	#	_handle_lane_press(1)
	#elif event.is_action_pressed("3"):
	#	_handle_lane_press(2)
	#elif event.is_action_pressed("4"):
	#	_handle_lane_press(3)
	#elif event.is_action_pressed("5"):
	#	_handle_lane_press(4)
	#elif event.is_action_pressed("6"):
	#	_handle_lane_press(5)
@onready var hit: AudioStreamPlayer = $hit
const PERFECT = preload("uid://cw8bp3p4k0aw1")
const GOOD = preload("uid://bnsnvhcjh3dmv")
const ESTRELLA_CUR = preload("uid://b1nr7undbxe6k")
const BAD = preload("uid://dq5c24poiayn")
const MISS = preload("uid://njhap2h0qs42")

func _handle_lane_press(lane: int) -> void:
	var lane_notes = notes[lane]
	if lane_notes.is_empty():
		return
	var note = lane_notes[0]
	var beat = note["beat"]
	var diff = abs($conductor.beat - beat)
	
	if note["type"] != "hold":
		if diff <= 0.05:
			lane_notes.pop_front()
			$hit.play()
			text_s = "PERFECT"
			estrella_cursor.texture = PERFECT
			raw_s += 1.0
			combo += 2
		elif diff <= 0.10:
			lane_notes.pop_front()
			$hit.play()
			text_s = "GOOD"
			estrella_cursor.texture = GOOD
			raw_s += 0.75
			combo += 1
		elif diff <= 0.15:
			lane_notes.pop_front()
			$hit.play()
			text_s = "NORMAL"
			estrella_cursor.texture = ESTRELLA_CUR
			raw_s += 0.5
			combo = 0
		elif diff <= 0.17:
			lane_notes.pop_front()
			$hit.play()
			text_s = "BAD"
			estrella_cursor.texture = BAD
			raw_s += 0.25
			combo = 0
	elif diff <= 0.50:
		note["holding"] = true
		$hit.play()
		
	if total_notes > 0:
		score = round((raw_s / total_notes) * 1000000)
		
func _handle_lane_release(lane: int) -> void:
	var lane_notes = notes[lane]
	if lane_notes.is_empty():
		return
	var note = lane_notes[0]
	var beat = note["beat"]
	var end_hold = beat + note["duration"]
	var hold_diff = abs($conductor.beat - end_hold)
	if note["type"] == "hold" and note["holding"]:
		if hold_diff <= 0.05:
			lane_notes.pop_front()
			$hit.play()
			text_s = "PERFECT"
			estrella_cursor.texture = PERFECT
			raw_s += 1.0
			combo += 2
			note["holding"] = false
		elif hold_diff <= 0.15:
			lane_notes.pop_front()
			$hit.play()
			text_s = "GOOD"
			estrella_cursor.texture = GOOD
			raw_s += 1.0
			combo += 2
			note["holding"] = false
		elif hold_diff <= 0.35:
			lane_notes.pop_front()
			$hit.play()
			text_s = "NORMAL"
			estrella_cursor.texture = ESTRELLA_CUR
			raw_s += 1.0
			combo += 2
			note["holding"] = false
		elif hold_diff <= 0.50:
			lane_notes.pop_front()
			$hit.play()
			text_s = "BAD"
			estrella_cursor.texture = BAD
			raw_s += 1.0
			combo += 2
			note["holding"] = false
	if total_notes > 0:
		score = round((raw_s / total_notes) * 1000000)

	
