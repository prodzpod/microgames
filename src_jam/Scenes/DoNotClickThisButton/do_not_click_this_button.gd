extends Microgame

var Players: Array = ["-1"]

func _ready() -> void:
	if difficulty > 0: time = 5
	
func _process(delta: float):
	if time <= 0.5: for p in Players: win(p)

func on_greenheat(data: Dictionary):
	var player = data.id
	if player not in Players: Players.push_back(player)
	if data.type == "click" and get_node("Button").get_rect().has_point(Vector2(data.x * 1920 - 960, data.y * 1080 - 540)):
		lose(player)
		get_node("explosion").show()
		AudioManager.play("res://Scenes/DoNotClickThisButton/barrel-exploding-soundbible.ogg")
