extends Microgame

#GAMEPLAY
# drawing is locked until all symbols are drawn
# each user gets 1 chance to get it right, lose on first incorrect symbol
# drawing is relocked after winning/losing
# (line v/h seem to be prone to false negatives, may need to redo recorded gestures)

#region vars
var draw_users = {} # user_id: {points,}
const USER_DRAWING = preload("res://Scenes/RadioTaiso/UserDrawing.tscn")
@onready var drawings = $offset/drawings

@export var gesture_match_threshold = 0.7 # b-value minimum on gesture recog
@export_range(2,5,1) var game_gesture_count :int = 3 # how many gestures to have drawn

var mouse_down := false
var last_mpos : Vector2

#signal shapeDetected 
var gestures = preload("res://Scenes/RadioTaiso/recognizer/recognizer.gd").new()
var gestureJsonFilePath = "res://Scenes/RadioTaiso/recognizer/recordedGestures.json"
var loadedGestures = []
const maximumRecPoints = 512
const minimumRecPoints = 4

var savedGestures = []
var recording := false

var gesture_options:=["lineH","lineV","V","caret","circle","triangle","right","left"] # or dict with per gesture thresholds?
var target_gestures:= []

@onready var instructor = $offset/instructor
var draw_lock = true

var gesturesPerSecond = 2
#endregion

func _ready():
	game_gesture_count = 3 + min(6, floor(difficulty / 20))
	time *= pow(0.95, 1 + (difficulty / 10.0))
	gesturesPerSecond *= pow(0.8, 1 + (difficulty / 10.0))
	loadSavedGesturesFromJson(gestureJsonFilePath) # gesture loading from godot 1dollar project - see recognizer.gd 
	
	pause_time = true
	for i in range(game_gesture_count):
		target_gestures.append(gesture_options.pick_random())
	# run instructor showing targets
	
func start():
	instructor.play_seq(target_gestures)
	var wait_tween = get_tree().create_tween()
	wait_tween.tween_property(instructor.sprite_wait, "position:x", 800, game_gesture_count*gesturesPerSecond)
	wait_tween.parallel().tween_property(instructor.sprite_wait, "modulate", Color.TRANSPARENT, game_gesture_count*gesturesPerSecond)

func _process(_delta):
	if mouse_down:
		var mpos = get_global_mouse_position()
		if last_mpos != mpos: # to prevent a bunch of points building up on top of each other
			proxy_greenheat(mpos)
		last_mpos = mpos

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			mouse_down = true
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_released():
			proxy_greenheat(get_local_mouse_position(),"release")
			mouse_down = false

func proxy_greenheat(mpos,click_type="drag"):
	var ssize = Vector2(get_window().size)
	mpos = (mpos+ssize/2.0)/ssize # have to correct the offset here
	var proxy_data = {
		"id":"LOCAL",
		"color":"#ff36b2",
		"type":click_type,
		"x":mpos.x,
		"y":mpos.y,
	}
	on_greenheat(proxy_data)

func init_user(data):
	var color = Color(data.color) if data.color != "#000000" else Color.WHITE
	draw_users[data.id] = {
		"id":data.id,
		"active":false,
		"color": color,
		"points":[],
		"gestures":[],
		"tally":0,
		"complete":false,
	}

func on_greenheat(data: Dictionary):
	if pause_time: return
	var id = data.id
	if id not in draw_users:
		init_user(data)
	if not draw_lock:
		var user = draw_users[id]
		if data.type == "drag" and not user.complete: 
			if !user.active: # if a drawing/line not yet set
				var drawing = USER_DRAWING.instantiate()
				drawings.add_child(drawing)
				user.active = drawing
				user.active.line.modulate = user.color
			if !user.complete:
				var res = get_window().size 
				var point = Vector2(data.x*res.x,data.y*res.y)
				user.active.line.add_point(point)
				user.active.head.position = point
				user.active.particles.position = point
				
		else: # any release/click/etc. 
			if user.active and not user.complete:
				if user.gestures.size() < game_gesture_count: # if still room in the gesture list
					var p:PackedVector2Array = user.active.line.points.duplicate()
					var g = check_gesture(p)
					user.gestures.append(g)
					if g == target_gestures[user.gestures.size()-1]: # if the gesture matches the target in at the right index
						user.tally += 1
						var chime = AudioManager.play("res://Scenes/RadioTaiso/assets/chime.ogg")
						if chime: chime.pitch_scale = 0.8 + user.tally/5.0
						instructor.pulse_icon(user.gestures.size()-1,true)
					else:
						instructor.pulse_icon(user.gestures.size()-1,false)
						user.complete = true
						lose(id)
						instructor.sprite.play('lose')
					if user.gestures.size() == game_gesture_count: # if we're full up
						user.complete = true
						if user.tally == game_gesture_count:
							win(id) # win if all match
							instructor.sprite.play('win')
				
				# stroke visualization queue free
				user.active.kill() # init fadeout and queue free
				user.active = false
			
			

# no chat functionality used
#func on_chat(chat: String, data: Dictionary): pass

func check_gesture(points):
	if (points.size() > maximumRecPoints): return null
	if (points.size() < minimumRecPoints): return null
	
	var g = ""
	var gesture = gestures.recognize(points)
	#print(gesture)
	if gesture[1] < gesture_match_threshold:
		g = ""
		print('NO MATCH')
	else:
		#emit_signal("shapeDetected",gesture[0])
		g = gesture[0]

	return g
	
func loadSavedGesturesFromJson(path):
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		print("Failed to open file: ", FileAccess.get_open_error())
		return
	var json = file.get_as_text()
	if json.length() == 0:
		file.close()
		return
	
	var data = JSON.parse_string(json)
	if data == null: 
		return
	
	for gesture in data["gestures"]:
		var cleanedGesture = []
		for vectorval in str_to_var(gesture[1]):
			cleanedGesture.append(vectorval)
		var cleanedGestureData = []
		cleanedGestureData.append(str(gesture[0]))
		cleanedGestureData.append(cleanedGesture)
		loadedGestures.append(cleanedGestureData)
		savedGestures.append(gesture)

	for loadGesture in loadedGestures:
		var newGesture = preload("recognizer/unistroke.gd").new(loadGesture[0], loadGesture[1])
		gestures.Unistrokes.append(newGesture)
	
	#print ("Loaded ",loadedGestures.size()," gestures!")
	
