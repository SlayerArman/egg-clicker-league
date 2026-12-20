extends Control

@onready var egg_title_label: Label = $UI/VBox/EggTitleLabel
@onready var coins_label: Label = $UI/VBox/CoinsLabel
@onready var hp_label: Label = $UI/VBox/HPLabel
@onready var egg_button: BaseButton = $EggButton
@onready var egg_visual: EggVisual = $EggButton/EggVisual

var egg_roster: Array[EggData] = []
var egg_level: int = 1
var current_egg: EggData
var max_hp: int = 10
var current_hp: int = 10
var tap_power: int = 1
var coins: int = 0
var is_transitioning: bool = false


func _ready() -> void:
	_build_default_roster()
	egg_button.pressed.connect(_on_egg_pressed)
	_setup_egg(egg_level)


func _build_default_roster() -> void:
	var presets: Array[Dictionary] = [
		{"name": "Meadow Egg", "hp": 10, "reward": 5, "base": Color(0.98, 0.94, 0.84), "spot": Color(0.84, 0.74, 0.56)},
		{"name": "Robinshell Egg", "hp": 20, "reward": 12, "base": Color(0.62, 0.88, 0.91), "spot": Color(0.42, 0.68, 0.74)},
		{"name": "Ember Egg", "hp": 35, "reward": 25, "base": Color(0.96, 0.55, 0.40), "spot": Color(0.76, 0.30, 0.20)},
		{"name": "Jade Egg", "hp": 60, "reward": 45, "base": Color(0.48, 0.82, 0.58), "spot": Color(0.28, 0.60, 0.38)},
		{"name": "Royal Amethyst", "hp": 95, "reward": 80, "base": Color(0.72, 0.56, 0.92), "spot": Color(0.48, 0.32, 0.68)},
		{"name": "Golden Egg", "hp": 150, "reward": 150, "base": Color(0.98, 0.82, 0.28), "spot": Color(0.85, 0.62, 0.12)},
	]
	for p in presets:
		var data := EggData.new()
		data.egg_name = p["name"]
		data.max_hp = p["hp"]
		data.coin_reward = p["reward"]
		data.base_color = p["base"]
		data.spot_color = p["spot"]
		egg_roster.append(data)


func _setup_egg(level: int) -> void:
	egg_level = level
	var idx: int = (level - 1) % egg_roster.size()
	var cycle: int = int((level - 1) / float(egg_roster.size()))
	current_egg = egg_roster[idx]
	
	var multiplier: float = pow(2.2, cycle)
	max_hp = int(current_egg.max_hp * multiplier)
	current_hp = max_hp
	
	egg_visual.setup(current_egg)
	_update_ui()


func _on_egg_pressed() -> void:
	if is_transitioning:
		return
	
	current_hp = maxi(current_hp - tap_power, 0)
	var ratio_damaged: float = 1.0 - (float(current_hp) / float(max_hp))
	egg_visual.set_crack_progress(ratio_damaged)
	
	if current_hp == 0:
		_on_egg_broken()
	else:
		_update_ui()


func _on_egg_broken() -> void:
	is_transitioning = true
	var cycle: int = int((egg_level - 1) / float(egg_roster.size()))
	coins += int(current_egg.coin_reward * pow(2.0, cycle))
	_update_ui()
	
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(egg_button, "scale", Vector2.ZERO, 0.18)
	await tween.finished
	
	_setup_egg(egg_level + 1)
	egg_button.scale = Vector2.ZERO
	
	var tween_in := create_tween()
	tween_in.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween_in.tween_property(egg_button, "scale", Vector2.ONE, 0.25)
	await tween_in.finished
	
	is_transitioning = false


func _update_ui() -> void:
	egg_title_label.text = "#%d %s" % [egg_level, current_egg.egg_name]
	coins_label.text = "Coins: %d" % coins
	hp_label.text = "%d / %d" % [current_hp, max_hp]
