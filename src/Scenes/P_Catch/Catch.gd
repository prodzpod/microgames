extends Microgame
var radius := 32.
var speed := 40.
var delay := 2.
var _delay := 2.
var start_time: float
func _ready() -> void:
	if Main.JAM_MODE: time = 3.7 + (2400 / (5 * pow(2, difficulty / 10.0) * 60))

func start():
	radius = randf_range(32, 128) * pow(0.8, difficulty / 10.0)
	speed = randf_range(5, 10) * pow(2, difficulty / 10.0)
	delay = randf_range(0.2, 3.7)
	_delay = delay
	$Circle.show()
	$Circle.position.x = randf_range(-960 + radius, 960 - radius)
	$Circle.position.y = - 542 - radius
	$Circle.queue_redraw()
	start_time = Time.get_unix_time_from_system()
	
func _process(delta: float) -> void:
	if _delay > 0:
		_delay -= delta
		return
	$Circle.position.y += delta * speed * 60

func on_greenheat(data: Dictionary):
	#print(data)
	if data.y < 0: return
	if data.type != "click": return
	if data.id in _completed_ids: return
	var pos := Vector2(data.x * 1920 - 960, data.y * 1080 - 540)
	var delta: float = (data.time / 1000) - start_time - delay # ((data.time / 1000) - (data.latency * 2) - (3.5 - 1.482)) - start_time - delay
	var cpos: float = -542 - radius + (delta * speed * 60) # -542 - radius + (delta * speed * 60)
	if pos.distance_to(Vector2($Circle.position.x, cpos)) < radius: win(data.id)
	var cross: Node2D = preload("res://Scenes/P_Catch/Cross.tscn").instantiate()
	add_child(cross)
	cross.position = pos
