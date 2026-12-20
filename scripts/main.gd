extends Control

const FLOATING_TEXT_SCENE: PackedScene = preload("res://scenes/floating_text.tscn")

@onready var egg_title_label: Label = $UI/VBox/EggTitleLabel
@onready var coins_label: Label = $UI/VBox/TopRow/CoinsLabel
@onready var mute_button: Button = $UI/VBox/TopRow/MuteButton
@onready var hp_bar: ProgressBar = $UI/VBox/HPBar
@onready var hp_label: Label = $UI/VBox/HPLabel
@onready var egg_button: BaseButton = $EggButton
@onready var egg_sprite: AnimatedSprite2D = $EggButton/EggSprite
@onready var tap_particles: CPUParticles2D = $EggButton/TapParticles
@onready var break_particles: CPUParticles2D = $EggButton/BreakParticles

var egg_index: int = 0 # 0 to 19
var max_clicks: int = 10
var clicks_left: int = 10
var tap_power: int = 1
var coins: int = 0
var is_opening: bool = false

var _base_sprite_scale: Vector2 = Vector2.ONE
var _base_button_pos: Vector2 = Vector2.ZERO
var _last_crack_frame: int = 0

var _bar_tween: Tween
var _pop_tween: Tween
var _flash_tween: Tween
var _shake_tween: Tween


func _ready() -> void:
	get_tree().set_auto_accept_quit(false)
	
	mute_button.pressed.connect(_on_mute_pressed)
	_base_sprite_scale = egg_sprite.scale
	await get_tree().process_frame
	_base_button_pos = egg_button.position
	egg_button.pressed.connect(_on_egg_pressed)
	
	_load_progress()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_save_progress()
		NOTIFICATION_WM_CLOSE_REQUEST:
			_save_progress()
			get_tree().quit()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_save_progress()
			get_tree().quit()


func _load_progress() -> void:
	var saved: Dictionary = SaveManager.load_game()
	egg_index = clampi(saved["egg_index"], 0, EggConstants.EGGS.size() - 1)
	coins = maxi(saved["coins"], 0)
	tap_power = maxi(saved["tap_power"], 1)
	
	# Restore mute state
	var saved_muted: bool = saved["is_muted"]
	AudioManager.is_muted = saved_muted
	var bus_idx: int = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_idx, saved_muted)
	mute_button.text = "SFX: OFF" if saved_muted else "SFX: ON"
	
	_setup_egg(egg_index, saved["clicks_left"])


func _save_progress() -> void:
	var save_egg_index: int = egg_index
	var save_clicks_left: int = clicks_left
	if is_opening:
		save_egg_index = (egg_index + 1) % EggConstants.EGGS.size()
		save_clicks_left = EggConstants.EGGS[save_egg_index]["clicks"]
	
	SaveManager.save_game({
		"egg_index": save_egg_index,
		"clicks_left": save_clicks_left,
		"coins": coins,
		"tap_power": tap_power,
		"is_muted": AudioManager.is_muted,
	})


func _setup_egg(index: int, override_clicks_left: int = -1) -> void:
	egg_index = clampi(index, 0, EggConstants.EGGS.size() - 1)
	var data: Dictionary = EggConstants.EGGS[egg_index]
	
	max_clicks = data["clicks"]
	if override_clicks_left > 0 and override_clicks_left <= max_clicks:
		clicks_left = override_clicks_left
	else:
		clicks_left = max_clicks
	
	is_opening = false
	_last_crack_frame = 0
	
	var anim_name: String = data["anim"]
	if egg_sprite.sprite_frames and egg_sprite.sprite_frames.has_animation(anim_name):
		egg_sprite.animation = anim_name
		egg_sprite.pause()
		_update_crack_frame()
	else:
		push_warning("Missing animation in SpriteFrames: " + anim_name)
	
	egg_sprite.scale = _base_sprite_scale
	egg_sprite.rotation = 0.0
	egg_sprite.modulate = Color.WHITE
	_update_ui()


func _on_egg_pressed() -> void:
	if is_opening:
		return
	
	clicks_left = maxi(clicks_left - tap_power, 0)
	var advanced_crack: bool = false
	
	if clicks_left > 0:
		advanced_crack = _update_crack_frame()
	
	_play_jiggle(advanced_crack)
	if advanced_crack:
		AudioManager.play_crack()
	else:
		AudioManager.play_tap()
	_play_hit_flash()
	_spawn_tap_particles(advanced_crack)
	_spawn_floating_text("-%d" % tap_power, advanced_crack)
	_play_shake(12.0 if advanced_crack else 5.0)
	
	Input.vibrate_handheld(22 if advanced_crack else 12)
	
	if clicks_left == 0:
		_play_open_sequence()
	else:
		_update_ui()


func _update_crack_frame() -> bool:
	var clicks_done: int = max_clicks - clicks_left
	var progress: float = float(clicks_done) / float(max_clicks)
	var target_frame: int = mini(
		int(progress * EggConstants.CRACK_FRAME_COUNT),
		EggConstants.CRACK_FRAME_COUNT - 1
	)
	var changed: bool = target_frame > _last_crack_frame
	_last_crack_frame = target_frame
	egg_sprite.frame = target_frame
	return changed


func _play_jiggle(extra_punch: bool) -> void:
	if _pop_tween and _pop_tween.is_valid():
		_pop_tween.kill()
	
	var squash: Vector2 = Vector2(1.24, 0.78) if extra_punch else Vector2(1.16, 0.85)
	var tilt_deg: float = randf_range(9.0, 14.0) if extra_punch else randf_range(5.0, 9.0)
	var tilt_dir: float = -1.0 if randf() < 0.5 else 1.0
	
	egg_sprite.scale = _base_sprite_scale * squash
	egg_sprite.rotation_degrees = tilt_deg * tilt_dir
	
	_pop_tween = create_tween().set_parallel(true)
	_pop_tween.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_property(egg_sprite, "scale", _base_sprite_scale, 0.42)
	_pop_tween.tween_property(egg_sprite, "rotation_degrees", 0.0, 0.45)


func _play_hit_flash() -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()
	
	egg_sprite.modulate = Color(1.6, 1.6, 1.6, 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(egg_sprite, "modulate", Color.WHITE, 0.11)


func _spawn_tap_particles(extra_burst: bool) -> void:
	var spawn_global: Vector2 = get_global_mouse_position()
	tap_particles.global_position = spawn_global
	tap_particles.amount = 16 if extra_burst else 9
	tap_particles.restart()
	tap_particles.emitting = true


func _spawn_floating_text(value_text: String, highlight: bool) -> void:
	var ft: FloatingText = FLOATING_TEXT_SCENE.instantiate()
	add_child(ft)
	var spawn_pos: Vector2 = get_global_mouse_position() + Vector2(0, -30)
	ft.play(value_text, spawn_pos, highlight)


func _play_shake(strength: float) -> void:
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()
	
	_shake_tween = create_tween()
	_shake_tween.tween_property(egg_button, "position", _base_button_pos + Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.03)
	_shake_tween.tween_property(egg_button, "position", _base_button_pos + Vector2(randf_range(-strength * 0.5, strength * 0.5), randf_range(-strength * 0.5, strength * 0.5)), 0.03)
	_shake_tween.tween_property(egg_button, "position", _base_button_pos, 0.04)


func _play_open_sequence() -> void:
	is_opening = true
	var data: Dictionary = EggConstants.EGGS[egg_index]
	coins += data["reward"]
	_update_ui()
	_save_progress()
	
	break_particles.restart()
	break_particles.emitting = true
	AudioManager.play_break()
	_play_shake(18.0)
	Input.vibrate_handheld(60)
	
	var anim_name: String = data["anim"]
	if egg_sprite.sprite_frames and egg_sprite.sprite_frames.has_animation(anim_name):
		egg_sprite.frame = EggConstants.OPEN_START_FRAME
		egg_sprite.play(anim_name)
		await egg_sprite.animation_finished
	else:
		await get_tree().create_timer(0.35).timeout
	
	var out_tween := create_tween()
	out_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	out_tween.tween_property(egg_sprite, "scale", Vector2.ZERO, 0.16)
	await out_tween.finished
	
	var next_index: int = (egg_index + 1) % EggConstants.EGGS.size()
	_setup_egg(next_index)
	_save_progress()
	
	egg_sprite.scale = Vector2.ZERO
	var in_tween := create_tween()
	in_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	in_tween.tween_property(egg_sprite, "scale", _base_sprite_scale, 0.28)


func _update_ui() -> void:
	var data: Dictionary = EggConstants.EGGS[egg_index]
	egg_title_label.text = "#%d %s" % [egg_index + 1, data["name"]]
	coins_label.text = "Coins: %d" % coins
	hp_label.text = "%d / %d" % [clicks_left, max_clicks]
	
	hp_bar.max_value = max_clicks
	if _bar_tween and _bar_tween.is_valid():
		_bar_tween.kill()
	_bar_tween = create_tween()
	_bar_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_bar_tween.tween_property(hp_bar, "value", float(clicks_left), 0.14)


func _on_mute_pressed() -> void:
	var muted: bool = AudioManager.toggle_mute()
	mute_button.text = "SFX: OFF" if muted else "SFX: ON"
	_save_progress()
