class_name LinearTransition extends Transition
@export var from := Vector2(-960, -540-1080)
@export var to := Vector2(-960, 540)

func _ready() -> void:
	color = Color.BLACK
	position = from
	size = Vector2(1920, 1080)

func process_in(delta: float) -> void:
	var t: float = _ease(time / time_in)
	position.x = lerp(from.x, -960., t)
	position.y = lerp(from.y, -540., t)

func process_out(delta: float) -> void:
	var t: float = _ease((time - max(Main.GRACE_PERIOD, time_in)) / time_out)
	position.x = lerp(-960., to.x, t)
	position.y = lerp(-540., to.y, t)

func _ease(f: float):
	return clamp(pow(f, 3), 0, 1)
