class_name EggVisual
extends Control

var base_color: Color = Color(0.98, 0.94, 0.85)
var spot_color: Color = Color(0.88, 0.80, 0.65)
var crack_color: Color = Color(0.25, 0.18, 0.14)
var crack_stage: int = 0

var _spots: Array[Vector3] = [
	Vector3(-0.22, -0.15, 0.08),
	Vector3(0.20, 0.05, 0.10),
	Vector3(-0.10, 0.28, 0.07),
	Vector3(0.18, -0.28, 0.05),
	Vector3(-0.28, 0.18, 0.06),
]

func setup(data: EggData) -> void:
	base_color = data.base_color
	spot_color = data.spot_color
	crack_color = data.crack_color
	crack_stage = 0
	queue_redraw()

func set_crack_progress(ratio_damaged: float) -> void:
	var new_stage: int = 0
	if ratio_damaged >= 0.75:
		new_stage = 3
	elif ratio_damaged >= 0.50:
		new_stage = 2
	elif ratio_damaged >= 0.25:
		new_stage = 1
	
	if new_stage != crack_stage:
		crack_stage = new_stage
		queue_redraw()

func _draw() -> void:
	var c: Vector2 = size * 0.5
	var rx: float = size.x * 0.42
	var ry: float = size.y * 0.46
	
	var pts: PackedVector2Array = PackedVector2Array()
	var segments: int = 48
	for i in range(segments):
		var angle: float = (TAU * i) / segments
		var taper: float = 1.0 - 0.18 * sin(angle)
		var px: float = c.x + cos(angle) * rx * taper
		var py: float = c.y + sin(angle) * ry
		pts.append(Vector2(px, py))
	
	var shadow_pts: PackedVector2Array = PackedVector2Array()
	for p in pts:
		shadow_pts.append(p + Vector2(0, 18))
	draw_colored_polygon(shadow_pts, Color(0, 0, 0, 0.15))
	
	draw_colored_polygon(pts, base_color)
	var outline: PackedVector2Array = pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, base_color.darkened(0.3), 8.0, true)
	
	for s in _spots:
		var sp: Vector2 = Vector2(c.x + s.x * rx * 1.4, c.y + s.y * ry * 1.4)
		draw_circle(sp, s.z * rx * 1.5, spot_color)
	
	draw_circle(c + Vector2(-rx * 0.35, -ry * 0.35), rx * 0.16, Color(1, 1, 1, 0.35))
	
	if crack_stage >= 1:
		var crack1 := PackedVector2Array([
			c + Vector2(-rx * 0.15, -ry * 0.25),
			c + Vector2(rx * 0.05, -ry * 0.05),
			c + Vector2(-rx * 0.10, ry * 0.10),
		])
		draw_polyline(crack1, crack_color, 7.0, true)
		
	if crack_stage >= 2:
		var crack2 := PackedVector2Array([
			c + Vector2(rx * 0.05, -ry * 0.05),
			c + Vector2(rx * 0.28, -ry * 0.18),
			c + Vector2(rx * 0.42, -ry * 0.02),
		])
		var crack3 := PackedVector2Array([
			c + Vector2(-rx * 0.10, ry * 0.10),
			c + Vector2(-rx * 0.38, ry * 0.22),
		])
		draw_polyline(crack2, crack_color, 7.0, true)
		draw_polyline(crack3, crack_color, 6.0, true)
		
	if crack_stage >= 3:
		var crack4 := PackedVector2Array([
			c + Vector2(-rx * 0.10, ry * 0.10),
			c + Vector2(rx * 0.14, ry * 0.32),
			c + Vector2(rx * 0.04, ry * 0.52),
		])
		var crack5 := PackedVector2Array([
			c + Vector2(-rx * 0.15, -ry * 0.25),
			c + Vector2(-rx * 0.32, -ry * 0.48),
		])
		draw_polyline(crack4, crack_color, 8.0, true)
		draw_polyline(crack5, crack_color, 7.0, true)
