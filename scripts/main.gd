extends Control

@onready var egg_title_label: Label = $UI/VBox/EggTitleLabel
@onready var hp_label: Label = $UI/VBox/HPLabel
@onready var egg_button: BaseButton = $EggButton

var egg_level: int = 1
var max_hp: int = 10
var current_hp: int = 10
var tap_power: int = 1


func _ready() -> void:
	egg_button.pressed.connect(_on_egg_pressed)
	_setup_egg(egg_level)


func _setup_egg(level: int) -> void:
	egg_level = level
	max_hp = int(10 * pow(1.5, level - 1))
	current_hp = max_hp
	_update_ui()


func _on_egg_pressed() -> void:
	current_hp = maxi(current_hp - tap_power, 0)
	if current_hp == 0:
		_on_egg_broken()
	else:
		_update_ui()


func _on_egg_broken() -> void:
	egg_level += 1
	_setup_egg(egg_level)


func _update_ui() -> void:
	egg_title_label.text = "Egg #%d" % egg_level
	hp_label.text = "%d / %d" % [current_hp, max_hp]
