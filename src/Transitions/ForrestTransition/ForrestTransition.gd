class_name ForrestTransition extends Transition
@export var animation: String

func _ready() -> void:
	var sprite: AnimatedSprite2D = $Sprite
	sprite.animation_finished.connect(change_phase)
	sprite.play(animation)

func process_out(delta: float):
	if phase < 2: 
		phase = 2
		var sprite: AnimatedSprite2D = $Sprite
		sprite.play_backwards(animation)

var phase = 0
func change_phase():
	var sprite: AnimatedSprite2D = $Sprite
	if phase == 0: sprite.play("BG_Guy" if animation == "Guy" else "BG")
	if phase == 0 or phase == 2: phase += 1
