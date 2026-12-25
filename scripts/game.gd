extends Node2D

var screen_size : Vector2
var vw : float
var vh : float

#var notes = [
#	[{"beat": 2, "type": "normal"}, {"beat": 7, "type": "normal"}],
#	[{"beat": 3, "type": "normal"}, {"beat": 8, "type": "normal"}],
#	[{"beat": 4, "type": "normal"}, {"beat": 9, "type": "normal"}],
#	[{"beat": 5, "type": "normal"}, {"beat": 10, "type": "normal"}]
#]

var notes = [
	[],
	[],
	[],
	[],
	[],
	[]
]

var score := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	screen_size = get_viewport_rect().size
	vw = screen_size.x
	vh = screen_size.y
	
	_load_chart()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	queue_redraw()

	for i in 4:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			if note["beat"] < $conductor.beat - 0.5:
				lane.pop_front()
			else:
				break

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
	var pf = FileAccess.open('res://charts/pf.json', FileAccess.READ).get_as_text()
	var data = JSON.parse_string(pf)
	for note in data:
		var lane = int(note["midi"]) % 4

		notes[lane].append({
		"beat": note["time"] * $conductor.bpm / 60.0,
		"duration": note["duration"] * $conductor.bpm / 60.0,
		"midi": note["midi"],
		"type": "normal"
	})
			
	
func _pov_x(i: int, y: float):
	
	var start_x := vw / 2.0 + (i - 3) * 5.0
	var end_x := vw * (i / 6.0)
	var final_x = lerp(start_x, end_x, y / vh)
	
	return final_x

# YAY IT WORKS now i need to draw judgement line and make notes follow perspective yikes
# i wanna search how to change thickness of the lines ok its just the next param
# OMG IT WORKSSSSSSSS

func _draw() -> void:
	for i in 7:
		var start = Vector2(_pov_x(i, 50), 50)
		var end = Vector2(_pov_x(i, 720), 720)
		draw_line(start, end, Color.WHITE)
		#if i < 4:
		#	var label_pos = Vector2(100 * (i+0.5) + 200, 620 + 30)
		#	draw_string(ThemeDB.fallback_font, label_pos, str(i+1), HORIZONTAL_ALIGNMENT_CENTER)

	var judge_start = Vector2(_pov_x(0, 600), 600)
	var judge_end = Vector2(_pov_x(6, 600), 600)
	draw_line(judge_start, judge_end, Color.WHITE, 2.5)

	for i in 4:
		for note in notes[i]:
			var beat = note["beat"]
			var y = 600 + 50 * ($conductor.beat - beat)
			var note_height = 55.0 * (y / vh) * note["duration"]
			var y_top = y - note_height
			var tleft = Vector2(_pov_x(i, y_top), y_top)
			var tright = Vector2(_pov_x(i + 1, y_top), y_top)
			var bleft = Vector2(_pov_x(i, y), y)
			var bright = Vector2(_pov_x(i + 1, y), y)
			
			draw_colored_polygon(PackedVector2Array([tleft, tright, bright, bleft]), Color(1.0, 0.614, 0.818, 0.8))
			#draw_line(start, end, Color.WHITE, 5)
	
	draw_string(ThemeDB.fallback_font, Vector2(60, 60), "Score: " + str(score))

# i want the notes to be rectangles instead of lines and i tried increasing its width but YIKES
# anyway i found out abt draw_coloured_polygon() so ima use it
# ok now i need to change this input from 1234 to cursor+z
func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("1"):
		_handle_lane_press(0)
	elif event.is_action_pressed("2"):
		_handle_lane_press(1)
	elif event.is_action_pressed("3"):
		_handle_lane_press(2)
	elif event.is_action_pressed("4"):
		_handle_lane_press(3)
	elif event.is_action_pressed("5"):
		_handle_lane_press(4)
	elif event.is_action_pressed("6"):
		_handle_lane_press(5)

func _handle_lane_press(lane: int) -> void:
	var lane_notes = notes[lane]
	if lane_notes.is_empty():
		return
	var note = lane_notes[0]
	var beat = note["beat"]
	if abs($conductor.beat - beat) <= 0.5:
		lane_notes.pop_front()
		score += 1
		

	
