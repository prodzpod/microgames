extends Microgame
func _ready() -> void:
	time *= pow(0.8, 1 + (difficulty / 10.0))

func on_greenheat(data: Dictionary):
	if data.type == "click": win(data.id)
