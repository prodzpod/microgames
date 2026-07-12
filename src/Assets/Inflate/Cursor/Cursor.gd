class_name Cursor extends Node2D
@export var max_life: float = 10

var life: float = max_life
var id: String = ''

@onready var sprite : Sprite2D = $Cursor
var sprite_index = 0 
var atlas

func _ready():
	atlas = sprite.texture

func _process(delta:float) -> void:
	life -= delta
	if life <= 0: 
		hide()
		InflateGame.instance.green_cursors.erase(id)
		queue_free()

func clear() -> void:
	InflateGame.instance.green_cursors.erase(id)
	queue_free()

func refresh(): life = max_life
