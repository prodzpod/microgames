class_name InflateGame extends Microgame
static var instance:InflateGame

func _enter_tree()-> void: instance = self

var GREENHEAT_BUTTONS: Array[GreenHeatButton] = []
var green_cursors: Dictionary = {}
var names = {}
var clicks = 0

@export var click_count_to_win := 20

@onready var dog_sprite = $Dog
@onready var hose_sprite = $Hose
@onready var pump_sprite = $Pump
@onready var progress_bar = $ProgressBar

func _ready() -> void:
	click_count_to_win += 2 * difficulty
	$ProgressBar.max_value = click_count_to_win
	clicks = 0
	pass
	
func _hit_detection(cursor: Cursor):
	for button in GREENHEAT_BUTTONS:
		if cursor.position.x >= button.position.x and cursor.position.y >= button.position.y:
			if cursor.position.x <= button.size.x + button.position.x and cursor.position.y <= button.size.y + button.position.y:
				inflate()

var cursors = {}
func on_greenheat(data: Dictionary) -> void:
	var cursor: Cursor
	if data.type == 'click' and data.id not in green_cursors:
		cursor = preload("res://Assets/Inflate/Cursor/Cursor.tscn").instantiate()
		cursor.get_node("Name").text = data.display_name
		
		#spawn cursor
		cursor.position = _get_screen_position(data.x,data.y)
		add_child(cursor)
		cursor.id = data.id
		green_cursors[data.id] = cursor
		_hit_detection(cursor)

	#clear
	elif data.id in green_cursors:
		if green_cursors[data.id]:
			green_cursors[data.id].position = _get_screen_position(data.x,data.y)
			if data.type == 'hover' or data.type == 'release':
				green_cursors[data.id].clear()

func get_twitch_name(id: String) -> String:
	if id not in names:
		if await IntegrationHelper.api_request('GET https://api.twitch.tv/helix/users',{'id': id}) == OK:
			names[id] = IntegrationHelper.result.data[0]["display_name"]
	if id in names: return names[id]
	else: return "anon"
	
func _get_screen_position(x: float, y: float) -> Vector2:
	var rect: Rect2 = get_viewport_rect()
	# ok yea ok yea alright man yea ok yea
	var newx = lerpf(rect.position.x - 960, rect.end.x - 960, x)
	var newy = lerpf(rect.position.y - 540, rect.end.y - 540, y)
	return Vector2(newx, newy)
	
func inflate() -> void:
	if clicks == 0:
		set_dog_inflate()
	clicks += 1
	$ProgressBar.value = clicks
	if not $Pump.is_playing():
		AudioManager.play("res://Assets/Inflate/skweak3.ogg")
		$Pump.play("default")
		$Hose.play("default")
		await get_tree().create_timer(1.0).timeout
		$Pump.stop()
		$Hose.stop()
		
	if clicks >= click_count_to_win:
		$Dog.frame = 5
		win('saladForrestCommunity')

func set_dog_inflate() -> void:
	const sprite_time = 1
	while clicks < click_count_to_win + 1:
		await get_tree().create_timer(0.75).timeout
		if clicks < click_count_to_win * 0.25:
			$Dog.frame = 0
			await get_tree().create_timer(sprite_time).timeout
			$Dog.frame = 1
		elif clicks < click_count_to_win * 0.50:
			$Dog.frame = 1
			await get_tree().create_timer(sprite_time).timeout
			$Dog.frame = 2
		elif clicks < click_count_to_win * 0.75:
			$Dog.frame = 2
			await get_tree().create_timer(sprite_time).timeout
			$Dog.frame = 3
		elif clicks < click_count_to_win:
			$Dog.frame = 3
			await get_tree().create_timer(sprite_time).timeout
			$Dog.frame = 4
