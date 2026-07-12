extends Node2D

@onready var sprite = $instr_sprite

var anim_queue = []
var playing_gestures = false

@onready var sprite_draw = $"../ui/draw"
@onready var sprite_wait = $"../ui/wait"
@onready var ui = $"../ui"

@onready var gesture_box = $bar/gesture_box
var icon_list = []

const SMILE = preload("uid://b7x08s7e4r7bw")
const SAD = preload("uid://b1afc34hqtomn")

#region icons
const CARET = preload("uid://88ggbnyfnjfs")
const CIRCLE = preload("uid://dh3yjc4ss6ta0")
const LEFT = preload("uid://ds32eeeg4rkoq")
const LINE_H = preload("uid://wwn68ls8hmnm")
const LINE_V = preload("uid://bt73ghiij7sk3")
const RIGHT = preload("uid://bwutw4sx7vbpl")
const TRIANGLE = preload("uid://wi368olpymo8")
const V = preload("uid://b2pkr2e1p4fm4")
var icons = {
	"caret":CARET,	
	"circle":CIRCLE,	
	"left":LEFT,	
	"lineH":LINE_H,	
	"lineV":LINE_V,	
	"right":RIGHT,	
	"triangle":TRIANGLE,	
	"V":V,	
}
#endregion

func _ready():
	var start_tween = get_tree().create_tween()
	#start_tween.set_ease(Tween.EASE_OUT_IN)
	start_tween.set_trans(Tween.TRANS_CUBIC)
	start_tween.tween_property(self, "position:y", 0.0, 1.5).from(1080)

func play_seq(gestures):
	playing_gestures = true
	anim_queue = gestures.duplicate()
	anim_queue.append("default")
	sprite.play("startup")

func _on_instr_sprite_animation_finished():
	if playing_gestures:
		var g = sprite.animation
		if g in icons:
			var new_icon = TextureRect.new()
			new_icon.texture = icons[g]
			new_icon.pivot_offset = Vector2(80,80)
			icon_list.append(new_icon)
			gesture_box.add_child(new_icon)
			var pulse_tween = get_tree().create_tween()
			pulse_tween.set_trans(Tween.TRANS_ELASTIC)
			pulse_tween.set_ease(Tween.EASE_OUT)
			pulse_tween.tween_property(new_icon, "scale", Vector2(1.0,1.0), 0.2).from(Vector2(0.2,0.2))
			
		var root = get_parent().get_parent()
		sprite.play(anim_queue.pop_front(), 2.0 / root.gesturesPerSecond)
		# all gestures played
		if anim_queue.size() == 0:
			playing_gestures = false
			sprite_wait.visible = false
			sprite_draw.visible = true
			root.draw_lock = false
			root.pause_time = false
			
			var draw_tween = get_tree().create_tween()
			draw_tween.tween_property(sprite_draw, "modulate", Color.TRANSPARENT, root.gesturesPerSecond * 0.7).from(Color.GREEN)
			draw_tween.parallel().tween_property(sprite_draw, "scale", Vector2(1.0,1.0), root.gesturesPerSecond * 0.6).from(Vector2(1.2,1.2))
			
func pulse_icon(i,match):
	if i > icon_list.size()-1: return
	
	var pulse_tween = get_tree().create_tween()
	pulse_tween.set_ease(Tween.EASE_OUT)
	pulse_tween.set_trans(Tween.TRANS_CUBIC)
	if match:
		pulse_tween.tween_property(icon_list[i], "scale", Vector2(1.4,1.4), 0.1)
		pulse_tween.tween_property(icon_list[i], "scale", Vector2(1.0,1.0), 0.1)
		spawn_face(true)		
	else:
		pulse_tween.tween_property(icon_list[i], "modulate", Color.RED, 0.1)
		pulse_tween.tween_property(icon_list[i], "modulate", Color.WHITE, 0.1)
		spawn_face(false)		

func spawn_face(match):
	# could attatch the username as a label also?
	var face_sprite = Sprite2D.new()
	if match:
		face_sprite.texture = SMILE
	else:
		face_sprite.texture = SAD
	ui.add_child(face_sprite)
	var sprite_tween = get_tree().create_tween()
	face_sprite.position.x = randf_range(80.0,1840)
	sprite_tween.tween_property(face_sprite, "position:y", 1110-256, 2.0).from(1100)
	sprite_tween.parallel().tween_property(face_sprite, "modulate", Color.TRANSPARENT, 2.0)
	sprite_tween.tween_callback(face_sprite.queue_free)
