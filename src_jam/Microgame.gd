class_name Microgame extends Node2D
@export var verb := "Do a thing!"
@export var time := 30.
@export var ljam_compatible := true
var difficulty = 0
var pause_time = false
var max_time = 0.1
func _process2(delta: float):
	if pause_time: return
	if time > 0:
		time -= delta
		if time <= 0: 
			# lcolonq: TIMEOUT
			end()
	else: time -= delta
	if time > max_time: max_time = time

func start(): pass

var _completed_ids := []
var _leaderboard_changed := false
func win(id: String):
	if time < -Main.GRACE_PERIOD or id in _completed_ids: return
	_completed_ids.append(id)
	AudioManager.play("res://tada.ogg")
	if id not in Main.instance.leaderboard: Main.instance.leaderboard[id] = 0
	Main.instance.leaderboard[id] += 1
	_leaderboard_changed = true
	if Main.JAM_MODE: end(true)

func lose(id: String):
	if time < -Main.GRACE_PERIOD or id in _completed_ids: return
	_completed_ids.append(id)
	AudioManager.play("res://error.ogg")
	if Main.JAM_MODE: end()

func end(just_won = false):
	if Main.in_grace_period: return
	if Main.JAM_MODE: Main.instance.ljam_finish(just_won)
	time = 0
	if _leaderboard_changed: Main.instance.save_leaderboard()
	Main.instance.end_microgame()

func on_greenheat(data: Dictionary): pass
func on_chat(chat: String, data: Dictionary): pass
