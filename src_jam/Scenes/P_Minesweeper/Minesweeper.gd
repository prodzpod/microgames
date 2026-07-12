class_name Minesweeper extends Microgame

var physical_board = []
var board = null
var flags = []
var WIDTH = 6.
var HEIGHT = 6.
var MINES = 5
var SQUARE_SIZE = 96.
func _ready() -> void:
	WIDTH = floor(6 + (difficulty / 5.0))
	HEIGHT = floor(6 + (difficulty / 5.0))
	MINES = floor(WIDTH * HEIGHT * 0.1)
	SQUARE_SIZE = 96 * 6 / WIDTH
	for x in WIDTH: 
		physical_board.push_back([])
		for y in HEIGHT:
			var square := TextureRect.new()
			square.texture = preload("res://Scenes/P_Minesweeper/uncovered.png")
			square.scale = Vector2(SQUARE_SIZE / 128, SQUARE_SIZE / 128)
			square.pivot_offset = square.size * square.scale / 2
			add_child(square)
			square.position = SQUARE_SIZE * Vector2(x - (WIDTH - 1) / 2, y - (HEIGHT - 1) / 2)
			physical_board[x].push_back(square)

var game_won = false;
func on_greenheat(data: Dictionary):
	if data.type != "click" or game_won: return
	var pos = Vector2(floor((data.x * 1920 - 960) / SQUARE_SIZE + (WIDTH - 1) / 2), floor((data.y * 1080 - 540) / SQUARE_SIZE + (HEIGHT - 1) / 2))
	if not in_board(pos.x, pos.y): return
	if data.button == "left":
		if board == null:
			generate_board(pos)
		uncover(data.id, pos)
		if board.all(func(x): return x.all(func(y): return y is bool and y == true or y is bool and y == false)):
			game_won = true
			for id in contributed: if id not in blown_up: win(id)
	elif data.button == "right":
		if board != null and board[pos.x][pos.y] is bool and board[pos.x][pos.y] == false: return
		if pos in flags:
			flags.erase(pos)
			(physical_board[pos.x][pos.y] as TextureRect).texture = preload("res://Scenes/P_Minesweeper/uncovered.png")
		else:
			flags.push_back(pos)
			(physical_board[pos.x][pos.y] as TextureRect).texture = preload("res://Scenes/P_Minesweeper/flag.png")

func generate_board(starting: Vector2):
	board = []
	for x in WIDTH: 
		board.push_back([])
		for y in HEIGHT:
			board[x].push_back(false)
	for x in range(starting.x - 1, starting.x + 2):
		for y in range(starting.y - 1, starting.y + 2):
			if in_board(x, y): board[x][y] = 0
	for mines in MINES:
		while true:
			var x = randi_range(0, WIDTH - 1)
			var y = randi_range(0, HEIGHT - 1)
			if board[x][y] is not bool or board[x][y] != false: continue
			board[x][y] = true
			break
	for x in WIDTH: 
		for y in HEIGHT:
			if board[x][y] is bool and board[x][y] == true: continue
			var count = 0
			for x2 in range(x - 1, x + 2):
				for y2 in range(y - 1, y + 2):
					if in_board(x2, y2) and board[x2][y2] is bool and board[x2][y2] == true: count += 1
			board[x][y] = count

var contributed := []
var blown_up := []
func uncover(id, pos):
	if not in_board(pos.x, pos.y) or board[pos.x][pos.y] is bool and board[pos.x][pos.y] == false or pos in flags: return
	var check = board[pos.x][pos.y]
	board[pos.x][pos.y] = false
	match check:
		true:
			blown_up.push_back(id)
			if Main.JAM_MODE: lose(id)
			AudioManager.play("res://Scenes/DoNotClickThisButton/barrel-exploding-soundbible.ogg")
			(physical_board[pos.x][pos.y] as TextureRect).texture = preload("res://Scenes/P_Minesweeper/mine.png")
		0:
			(physical_board[pos.x][pos.y] as TextureRect).texture = NUMBERS[0]
			for x in range(pos.x - 1, pos.x + 2):
				for y in range(pos.y - 1, pos.y + 2):
					uncover(id, Vector2(x, y))
		_:
			(physical_board[pos.x][pos.y] as TextureRect).texture = NUMBERS[check]
	contributed.push_back(id)
	
func in_board(x, y):
	return 0 <= x && x < WIDTH && 0 <= y && y < HEIGHT

const NUMBERS = [
	preload("res://Scenes/P_Minesweeper/0.png"),
	preload("res://Scenes/P_Minesweeper/1.png"),
	preload("res://Scenes/P_Minesweeper/2.png"),
	preload("res://Scenes/P_Minesweeper/3.png"),
	preload("res://Scenes/P_Minesweeper/4.png"),
	preload("res://Scenes/P_Minesweeper/5.png"),
	preload("res://Scenes/P_Minesweeper/6.png"),
	preload("res://Scenes/P_Minesweeper/7.png"),
	preload("res://Scenes/P_Minesweeper/8.png")
]
