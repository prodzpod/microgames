extends Microgame

@export var speed = .04

var target = position

var p_area = get_global_mouse_position
var area = CollisionShape2D
var winning_side = ""

func _ready() -> void:
	time *= pow(0.8, 1 + (difficulty / 10.0))
	$Fade/AnimationPlayer.play("fade")
	($"Puppet Hand" as Area2D).area_entered.connect(_on_area_entered)

func start():
	AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/puppet_conductor_start.ogg")
	AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/asmr.ogg")
	_direction()

var participants = []
func on_greenheat(data: Dictionary): 
	if data.type != "click": return
	if data.button == "left" || data.button == "right":
		if data.id not in participants: participants.append(data.id)
		target = Vector2(data.x * 1920 - 960, data.y * 1080 - 540)
	
func _physics_process(_delta: float) -> void:
	if position.distance_to(target) > 10:
		$"Puppet Hand".position = lerp($"Puppet Hand".position, target, speed)
	
func _on_area_entered(area: Area2D) -> void:
	#print: area, instead of compare, change p_area.global_position to global_mouse_position
	if area.name == winning_side:
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/puppet_rhythm_winner.ogg")
		get_node("DirectionalQueues").get_node("Lefts").visible = true
		get_node("DirectionalQueues").get_node("Rights").visible = true
		for id in participants: win(id)
	else:
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/puppet_rhythm_loser.ogg")
		get_node("DirectionalQueues").get_node("Lefts").visible = false
		get_node("DirectionalQueues").get_node("Rights").visible = false
		for id in participants: lose(id)

func _direction() -> void:
	if randi() % 2 == 0: # do left code
		winning_side = "Left_Hurtbox"
		get_node("DirectionalQueues").get_node("Lefts").visible = true
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/directional_audio.ogg")
		await get_tree().create_timer(1).timeout
		get_node("DirectionalQueues").get_node("Lefts").visible = false
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/directional_audio.ogg")
		await get_tree().create_timer(1).timeout
		get_node("DirectionalQueues").get_node("Lefts").visible = true
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/directional_audio.ogg")
	else: # do right code
		winning_side = "Right_Hurtbox"
		get_node("DirectionalQueues").get_node("Rights").visible = true
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/directional_audio.ogg")
		await get_tree().create_timer(1).timeout
		get_node("DirectionalQueues").get_node("Rights").visible = false
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/directional_audio.ogg")
		await get_tree().create_timer(1).timeout
		get_node("DirectionalQueues").get_node("Rights").visible = true
		AudioManager.play("res://Scenes/Puppet Rhythm/Audio Assets/directional_audio.ogg")
