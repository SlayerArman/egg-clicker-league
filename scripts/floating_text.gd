class_name FloatingText
extends Label


func play(value_text: String, start_pos: Vector2, is_crit: bool = false) -> void:
	text = value_text
	global_position = start_pos - (size * 0.5)
	modulate = Color(1.0, 0.85, 0.25) if is_crit else Color(1.0, 1.0, 1.0)
	scale = Vector2.ONE * (1.35 if is_crit else 1.0)
	pivot_offset = size * 0.5
	
	var drift_x: float = randf_range(-65.0, 65.0)
	var target_pos: Vector2 = global_position + Vector2(drift_x, -160.0)
	
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target_pos, 0.55)
	tween.tween_property(self, "scale", Vector2.ONE * 0.85, 0.55)
	tween.tween_property(self, "modulate:a", 0.0, 0.55).set_delay(0.15)
	tween.chain().tween_callback(queue_free)
