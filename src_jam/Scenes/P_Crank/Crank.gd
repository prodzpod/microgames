extends Microgame

const CENTER := Vector2(960, 540)
var last_pointer = {}
var rotations := 0.
var contribution = {}
var NEEDED_ROTATION = 10

var flip_direction := false
func _ready() -> void:
	NEEDED_ROTATION = floor(NEEDED_ROTATION + (difficulty / 2.0))
	flip_direction = [true, false].pick_random()
	if flip_direction: $Arrow.scale.x = -1

func on_greenheat(data: Dictionary):
	if data.type == "hover": return
	var current := Vector2(data.x * 1920, data.y * 1080)
	if data.id in last_pointer:
		var previous := last_pointer[data.id] as Vector2
		var magnitude_change := (current - previous).length() / 200
		var angle_change := -angle_difference((current - CENTER).angle(), (previous - CENTER).angle()) / (PI * 2)
		if flip_direction: angle_change *= -1
		if angle_change < 0.3:
			var amount = max(0, magnitude_change * angle_change)
			if data.id not in contribution: contribution[data.id] = 0
			if contribution[data.id] >= 0: contribution[data.id] += amount
			rotations += amount
			$Amount.text = "[font_size=72]%d" % rotations
			if rotations >= 10:
				for id in contribution.keys():
					if contribution[id] >= 1: 
						win(id)
						contribution[id] = -1
	last_pointer[data.id] = current
