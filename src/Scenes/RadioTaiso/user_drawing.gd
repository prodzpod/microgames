extends Node2D

@onready var line = $Line
@onready var head = $Head
@onready var particles = $Particles

var death_queued := false
var life_time    := 0.0
var death_time   := 0.0
const TIMEOUT 	 := 1.0
const MAX_LIFE   := 15.0

var grad : Gradient
var grad_offset:= 0.0

func _ready():
	grad = line.gradient.duplicate() # make unique per instance
	line.gradient = grad

func _process(delta):
	life_time += delta
	var np = line.points.size()
	grad.set_offset(0,grad_offset)
	if life_time > MAX_LIFE:
		death_queued = true
	if death_queued:
		death_time += delta
		modulate = Color(Color.WHITE,TIMEOUT-death_time)
		grad_offset = lerp(grad_offset,(np-2.0)/np,0.04)
	else:
		grad_offset = lerp(grad_offset,(np-2.0)/np,0.002)

func kill():
	head.visible = false
	death_queued = true
	particles.emitting = false
	#anim fade start
	await get_tree().create_timer(TIMEOUT).timeout
	queue_free()
