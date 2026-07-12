class_name Main extends Node
static var instance: Main
func _enter_tree() -> void: instance = self

# type the name
const DEBUG_GAME = ""
const JAM_MODE = true

static var scenes: Array
static var transitions: Array
#static var channel: TwitchUser
static var leaderboard: Dictionary = {}
var current_game: Microgame

static var GRACE_PERIOD := 3. if not JAM_MODE else 0.
static var in_grace_period := false

static var games_completed = 0

func _ready() -> void:
	for scene in list_files("res://Scenes/" + DEBUG_GAME).filter(func(x): return x.ends_with(".tscn")):
		var res: PackedScene = load(scene)
		var inst = res.instantiate()
		if inst is Microgame and (!JAM_MODE or DEBUG_GAME != "" or inst.ljam_compatible): scenes.push_back(res)
	for transition in list_files("res://Transitions").filter(func(x): return x.ends_with(".tscn")):
		var res: PackedScene = load(transition)
		if res.instantiate() is Transition: transitions.push_back(res)
	#channel = await TwitchService.instance.get_current_user()
	#await IntegrationHelper.connect_websocket("wss://heat.prod.kr/" + channel.login, on_greenheat)
	#await IntegrationHelper.subscribe_eventsub("channel.chat.message", {
		#"broadcaster_user_id": channel.id,
		#"user_id": channel.id
	#}, on_chat)
	#if await IntegrationHelper.http_request("https://prod.kr/api/microgame_leaderboard") == OK:
		#print("Leaderboard Fetched: ", IntegrationHelper.result)
		#leaderboard = IntegrationHelper.result
	$Title.text = ""
	if JAM_MODE:
		JavaScriptBridge.eval("""
			window.LJamBridgeCallback = () => { console.log("??? ljam not set") };
			window.setLJamBridgeCallback = (cb) => window.LJamBridgeCallback = cb;
			window.addEventListener("message", (e) => {
				if (e.data?.op === "start") {
					window.LJamBridgeCallback(e.data.difficulty);
				}
		})""")
		window = JavaScriptBridge.get_interface("window")
		console = JavaScriptBridge.get_interface("console")
		if window: window.setLJamBridgeCallback(_cb_ref)
		if console: console.log("GodotClass Jam Entry Loaded!")
	end_microgame()

func _process(delta: float) -> void:
	AudioManager.playing_this_frame.clear()
	if current_game and not in_grace_period and not _paused_transition: 
		current_game._process2(delta)
		$TimeBar.ratio = current_game.time / current_game.max_time
		$Time.text = "[font_size=24]Remaining Time: %0.2fs" % current_game.time
	
func list_files(dir: String, parent: String = ""):
	var subs := Array(ResourceLoader.list_directory(dir)).map(func(x): return dir + "/" + x)
	var dirs := subs.filter(func(x): return x.ends_with("/"))
	var res := subs.filter(func(x): return !x.ends_with("/"))
	for sdir in dirs: res.append_array(list_files(sdir))
	return res

var last_game: PackedScene
func spawn_microgame(difficulty: float = 0.):
	#print("spawn")
	if current_game: current_game.queue_free()
	var game: PackedScene = scenes.pick_random()
	if DEBUG_GAME == "": while true: 
		if game != last_game: break
		game = scenes.pick_random()
	current_game = game.instantiate()
	current_game.difficulty = difficulty
	$Game.add_child(current_game)
	last_game = game
	if JAM_MODE: ljam_start(current_game.verb)
	else: $Title.text = "[font_size=72]" + current_game.verb
	$TimeBar.show()
	$TimeBar.ratio = 1
func start_microgame():
	#print("start")
	if current_game: current_game.start()
	$Title.text = ""
func end_microgame():
	#print("end")
	var transition = transitions.pick_random().instantiate()
	add_child(transition)
	Main.in_grace_period = true
	Main.games_completed += 1
	if not JAM_MODE: $Title.text = "[font_size=72]" + str(Main.games_completed + 1)
	$Time.text = ""
	$TimeBar.hide()

static var users = {}
static func DEFAULT_USER() -> Dictionary: return {
		"login": "anonymous_chatter",
		"display_name": "Anonymous Chatter",
		"description": "",
		"color": "#000000",
		"profile_image_url": "",
		"offline_image_url": "",
		"created_at": "2016-12-14T20:32:28Z"
	}

#static var fetching = []
#static func get_user(id: String) -> Dictionary:
	#if id in users: return users[id]
	#if id.begins_with("A") or id.begins_with("U"): return DEFAULT_USER()
	#while id in fetching: await instance.get_tree().create_timer(0).timeout
	#fetching.push_back(id)
	#if await IntegrationHelper.api_request("GET https://api.twitch.tv/helix/users", {"id": id}) != OK: 
		#fetching.erase(id)
		#return DEFAULT_USER()
	#fetching.erase(id)
	#users[id] = IntegrationHelper.result.data[0]
	#return users[id]
#
#func on_greenheat(_data: String) -> void:
	#var data = JSON.parse_string(_data)
	#if not current_game: return
	#var extra: Dictionary = await get_user(data.id)
	#for k in extra.keys(): 
		#if k in ["id", "is_anonymous", "type", "x", "y", "button", "shift", "ctrl", "alt", "time", "latency", "latency_ms", "mobile"]: continue
		#data[k] = extra[k]
	#if "color" not in data: data.color = "#000000"
	#current_game.on_greenheat(data)
#
#func on_chat(data: Dictionary) -> void:
	#if not current_game: return
	#var chat: String = await IntegrationHelper.format_chat(data, "{text}")
	#var extra: Dictionary = await get_user(data.chatter_user_id)
	#if "color" not in extra: extra.color = "#000000"
	#current_game.on_chat(chat, extra)
#
#func get_profile_image(url: String) -> Texture2D:
	#if url != "" and await IntegrationHelper.http_request_raw(url):
		#return IntegrationHelper.bytes_to_image(IntegrationHelper.result)
	#return preload("res://icon.svg")

func save_leaderboard():
	#print("Saving Leaderboard:", JSON.stringify(leaderboard))
	await IntegrationHelper.http_request("POST https://prod.kr/api/update_leaderboard", {"pass": "H4R>::WH!T3::G!R!5"}, leaderboard)
	print("Leaderboard Updated!")
	if console: console.log("Leaderboard Updated!")

var jam_is_clicked = false
var jam_button = ""
func _input(_event: InputEvent) -> void:
	if DEBUG_GAME != "" and _event is InputEventKey:
		var event: InputEventKey = _event
		if not event.is_echo() and event.is_pressed():
			#print("key ", event.key_label)
			if current_game and not in_grace_period and event.keycode == KEY_S: current_game.end()
			if (not current_game or _paused_transition != null) and event.keycode == KEY_G: _on_ljam([{"data": { "op": "ready", "difficulty": games_completed * 10 }}])
	if not current_game: return
	if _event is InputEventMouse and JAM_MODE and current_game and not in_grace_period:
		var user: Dictionary = { 
			"id": "-1", 
			"is_anonymous": false, 
			"time": Time.get_unix_time_from_system() * 1000, 
			"latency": 0, 
			"latency_ms": 0, 
			"mobile": false, 
			"login": "green_chatter",
			"display_name": "Green Chatter",
			"description": "Participant of the LCOLONQ Game Jam!",
			"color": "#008000",
			"profile_image_url": "",
			"offline_image_url": "",
			"created_at": "2000-01-01T00:00:00Z"
		}
		user["x"] = _event.global_position.x / 240
		user["y"] = (_event.global_position.y - 12.5) / 135
		user["shift"] = Input.is_key_pressed(KEY_SHIFT)
		user["alt"] = Input.is_key_pressed(KEY_ALT)
		user["ctrl"] = Input.is_key_pressed(KEY_CTRL)
		if _event is InputEventMouseButton:
			var event: InputEventMouseButton = _event
			jam_is_clicked = event.pressed
			user["type"] = "click" if jam_is_clicked else "release"
			jam_button = "right" if event.button_index == MOUSE_BUTTON_RIGHT else "middle" if event.button_index == MOUSE_BUTTON_MASK_MIDDLE else "left"
		elif _event is InputEventMouseMotion and !_event.relative.is_zero_approx():
			user["type"] = "drag" if jam_is_clicked else "release"
		else: return
		user["button"] = jam_button
		current_game.on_greenheat(user)

var window
var console
var _cb_ref = JavaScriptBridge.create_callback(_on_ljam)
var _paused_transition
func _on_ljam(diff):
	Main.instance.spawn_microgame(diff[0])
	_paused_transition._pause_time = false
	_paused_transition.time = max(GRACE_PERIOD, _paused_transition.time_in)
	_paused_transition = null

func ljam_start(verb):
	#print("lj start")
	if window: window.parent.postMessage(make_object({"op": "started", "verb": verb}))
	if console: console.log("Sending Start!")

func ljam_finish(win):
	#print("lj finish")
	if window: window.parent.postMessage(make_object({"op": "done", "win": win}));
	if console: console.log("Sending Done!")

var is_ready = false
func ljam_ready(el):
	#print("lj ready")
	if not is_ready:
		if window: window.parent.postMessage(make_object({"op": "ready"}))
		if console: console.log("Sending Ready!")
		is_ready = true
	_paused_transition = el

func make_object(dict: Dictionary):
	var obj = JavaScriptBridge.create_object("Object")
	for k in dict.keys(): obj[k] = dict[k]
	return obj
