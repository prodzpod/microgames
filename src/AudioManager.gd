class_name AudioManager extends Object

static var cache = {}
static var playing = []
static var playing_this_frame = []
static var currentBGM = null
static var volume = { "BGM": 1, "SFX": 1 }

static func reset():
	playing = []

static var bgmFile = ""
static func play(file, source = null, isBGM = false):
	if not isBGM and Main.in_grace_period: return
	if source in playing_this_frame: return
	playing_this_frame.append(source)
	var player = AudioStreamPlayer2D.new()
	var stream: AudioStreamOggVorbis
	if file in cache: stream = cache[file]
	else:
		stream = ResourceLoader.load(file)
		cache[file] = stream
	if isBGM && file == bgmFile: return currentBGM
	player.set_stream(stream)
	player.finished.connect(func(): on_finished(player))
	playing.push_back(player)
	if isBGM:
		if currentBGM != null and currentBGM.is_playing():
			currentBGM.stop()
		currentBGM = player
		bgmFile = file
	player.set_volume_linear(volume["BGM" if isBGM else "SFX"])
	Main.instance.add_child(player)
	if source == null: 
		player.set_attenuation(0)
		player.panning_strength = 0
		player.max_distance = Limits.FLOAT_MAX
	else: player.global_position = source.global_position
	player.play()
	Main.instance.get_tree().process_frame.connect(func(): ensure_is_playing(player), CONNECT_ONE_SHOT)
	return player

static func pause_all():
	for x in playing: x.set_stream_paused(true)
	
static func resume_all():
	for x in playing: x.set_stream_paused(false)

static func ensure_is_playing(player):
	if not player.is_playing():
		Main.instance.add_child(player)
		player.play()
	
static func on_finished(player):
	if currentBGM == player:
		player.play()
	else:
		playing.remove_at(playing.find(player))
		player.queue_free()
