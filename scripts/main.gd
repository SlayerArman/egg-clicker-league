extends Control

@onready var egg_title_label: Label = $UI/VBox/EggTitleLabel
@onready var coins_label: Label = $UI/VBox/CoinsLabel
@onready var hp_label: Label = $UI/VBox/HPLabel
@onready var egg_button: BaseButton = $EggButton
@onready var egg_sprite: AnimatedSprite2D = $EggButton/EggSprite

var egg_index: int = 0 # 0 to 19
var max_clicks: int = 10
var clicks_left: int = 10
var tap_power: int = 1
var coins: int = 0
var is_opening: bool = false

var _base_sprite_scale: Vector2 = Vector2.ONE
var _pop_tween: Tween


func _ready() -> void:
	_base_sprite_scale = egg_sprite.scale
	egg_button.pressed.connect(_on_egg_pressed)
	_setup_egg(egg_index)


func _setup_egg(index: int) -> void:
	egg_index = clampi(index, 0, EggConstants.EGGS.size() - 1)
	var data: Dictionary = EggConstants.EGGS[egg_index]
	
	max_clicks = data["clicks"]
	clicks_left = max_clicks
	is_opening = false
	
	# Load the right animation and pause at frame 0 (unbroken)
	var anim_name: String = data["anim"]
	if egg_sprite.sprite_frames and egg_sprite.sprite_frames.has_animation(anim_name):
		egg_sprite.animation = anim_name
		egg_sprite.pause()
		egg_sprite.frame = 0
	else:
		push_warning("Missing animation in SpriteFrames: " + anim_name)
	
	egg_sprite.scale = _base_sprite_scale
	_update_ui()


func _on_egg_pressed() -> void:
	if is_opening:
		return
	
	clicks_left = maxi(clicks_left - tap_power, 0)
	_play_spring_pop()
	
	if clicks_left == 0:
		_play_open_sequence()
	else:
		_update_crack_frame()
		_update_ui()


func _update_crack_frame() -> void:
	# Maps damage progress (0.0 -> <1.0) onto frame indices 0..9
	var clicks_done: int = max_clicks - clicks_left
	var progress: float = float(clicks_done) / float(max_clicks)
	var target_frame: int = mini(
		int(progress * EggConstants.CRACK_FRAME_COUNT),
		EggConstants.CRACK_FRAME_COUNT - 1
	)
	egg_sprite.frame = target_frame


func _play_spring_pop() -> void:
	if _pop_tween and _pop_tween.is_valid():
		_pop_tween.kill()
	
	# Squash on impact, then spring back with a subtle overshoot
	egg_sprite.scale = _base_sprite_scale * Vector2(1.12, 0.88)
	_pop_tween = create_tween()
	_pop_tween.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_property(egg_sprite, "scale", _base_sprite_scale, 0.28)


func _play_open_sequence() -> void:
	is_opening = true
	var data: Dictionary = EggConstants.EGGS[egg_index]
	coins += data["reward"]
	_update_ui()
	
	# Jump to frame index 10 (11th frame) and play through index 14 (15th frame)
	var anim_name: String = data["anim"]
	if egg_sprite.sprite_frames and egg_sprite.sprite_frames.has_animation(anim_name):
		egg_sprite.frame = EggConstants.OPEN_START_FRAME
		egg_sprite.play(anim_name)
		await egg_sprite.animation_finished
	else:
		await get_tree().create_timer(0.3).timeout
	
	# Brief pop-out before swapping to the next egg
	var out_tween := create_tween()
	out_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	out_tween.tween_property(egg_sprite, "scale", Vector2.ZERO, 0.16)
	await out_tween.finished
	
	# Advance to next egg (wraps to egg_1 after egg_20 if desired, or stops)
	var next_index: int = (egg_index + 1) % EggConstants.EGGS.size()
	_setup_egg(next_index)
	
	# Bounce the new egg in
	egg_sprite.scale = Vector2.ZERO
	var in_tween := create_tween()
	in_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	in_tween.tween_property(egg_sprite, "scale", _base_sprite_scale, 0.24)


func _update_ui() -> void:
	var data: Dictionary = EggConstants.EGGS[egg_index]
	egg_title_label.text = "#%d %s" % [egg_index + 1, data["name"]]
	coins_label.text = "Coins: %d" % coins
	hp_label.text = "%d / %d" % [clicks_left, max_clicks]
