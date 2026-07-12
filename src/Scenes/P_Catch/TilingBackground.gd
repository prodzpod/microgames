class_name TilingBackground extends ColorRect
@export var color2: Color
@export var square_size: float = 64
@export var speed: Vector2

func _ready() -> void:
	size = Vector2((1920 + square_size * 2) * sqrt(2), (1920 + square_size * 2) * sqrt(2))
	pivot_offset = size / 2;

var tick: float = 0
func _process(delta: float) -> void:
	tick += delta
	queue_redraw()

func _draw() -> void:
	var start := Vector2(posmod(tick * speed.x, square_size * 2) - square_size * 2, posmod(tick * speed.y, square_size * 2) - square_size * 2) - size / 2
	var offset := start
	while offset.x < size.x / 2:
		offset.y = start.y
		while offset.y < size.y / 2:
			draw_rect(Rect2(offset, Vector2(square_size, square_size)), color)
			draw_rect(Rect2(offset + Vector2(square_size, 0), Vector2(square_size, square_size)), color2)
			draw_rect(Rect2(offset + Vector2(square_size, square_size), Vector2(square_size, square_size)), color)
			draw_rect(Rect2(offset + Vector2(0, square_size), Vector2(square_size, square_size)), color2)
			offset.y += square_size * 2
		offset.x += square_size * 2
