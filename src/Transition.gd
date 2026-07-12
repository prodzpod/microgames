class_name Transition extends ColorRect
@export var time_in = 1.
@export var time_out = 1.
var time = 0.
var paused = false
var _pause_time = false
func _process(delta: float) -> void:
	if _pause_time && time >= time_in: return
	time += delta
	if not paused and (Main.GRACE_PERIOD == 0 or (time - delta < Main.GRACE_PERIOD and time >= Main.GRACE_PERIOD)): 
		Main.in_grace_period = false
		paused = true
		if Main.JAM_MODE: 
			Main.instance.ljam_ready(self)
			_pause_time = true
		else: Main.instance.spawn_microgame()
	if time - delta <= time_in:
		process_in(delta)
	else:
		process_out(delta)
		if time >= max(time_in, Main.GRACE_PERIOD) + time_out: 
			Main.instance.start_microgame()
			queue_free()
func process_in(delta: float): pass
func process_out(delta: float): pass
