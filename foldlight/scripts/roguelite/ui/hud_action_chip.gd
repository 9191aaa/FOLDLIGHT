extends Control
## Desktop dash / active-skill chip: an ink tile with the action's glyph and a
## dark sweep for the remaining cooldown. Values come from update_hud only.
const Palette = preload("res://scripts/ui/foldlight_theme.gd")
const SkillArt = preload("res://scripts/roguelite/ui/active_skill_art.gd")

var kind: StringName = &"dash"
var _skill_id: StringName = &""
var _accent: Color = Palette.FOLD
var _remaining: float = 0.0
var _ready_state: bool = true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(78, 78)


func configure_skill(id: StringName, accent: Color) -> void:
	if id == _skill_id and accent == _accent:
		return
	_skill_id = id
	_accent = accent
	queue_redraw()


## remaining: share of the cooldown still to go (1 just used, 0 ready).
func configure_state(remaining: float, ready: bool) -> void:
	remaining = clampf(remaining, 0.0, 1.0)
	if is_equal_approx(remaining, _remaining) and ready == _ready_state:
		return
	_remaining = remaining
	_ready_state = ready
	queue_redraw()


func get_display_snapshot() -> Dictionary:
	return {"kind": kind, "skill_id": _skill_id, "remaining": _remaining, "ready": _ready_state}


func _draw() -> void:
	var rect := Rect2(Vector2(2, 2), size - Vector2(4, 4))
	var accent := Palette.GOLD if kind == &"active" else Palette.PAPER
	var empty := kind == &"active" and _skill_id.is_empty()
	var tile := StyleBoxFlat.new()
	tile.bg_color = Color(Palette.INK, 0.86)
	tile.set_corner_radius_all(12)
	tile.border_color = Color(accent, 0.9 if _ready_state and not empty else 0.32)
	tile.set_border_width_all(2 if _ready_state and not empty else 1)
	draw_style_box(tile, rect)
	var center := rect.get_center()
	var opacity := 1.0 if _ready_state else 0.55
	if kind == &"active":
		if empty:
			draw_arc(center, rect.size.x * 0.22, 0.0, TAU, 32, Color(Palette.MUTED, 0.5), 2.0, true)
		else:
			SkillArt.draw_icon(self, _skill_id, center, rect.size.x * 0.20, _accent, opacity)
	else:
		var arm := rect.size.x * 0.22
		var color := Color(Palette.PAPER, opacity)
		draw_line(center + Vector2(-arm, 0), center + Vector2(arm, 0), color, 3.0, true)
		draw_polyline(PackedVector2Array([center + Vector2(arm * 0.15, -arm * 0.75), center + Vector2(arm, 0), center + Vector2(arm * 0.15, arm * 0.75)]), color, 3.0, true)
	if not _ready_state and _remaining > 0.0:
		var sweep := PackedVector2Array([center])
		var start := -PI * 0.5
		var steps := 36
		for index in steps + 1:
			var angle := start + TAU * _remaining * float(index) / float(steps)
			sweep.append(center + Vector2.from_angle(angle) * rect.size.x)
		var clipped := Geometry2D.intersect_polygons(sweep, PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]))
		for polygon in clipped:
			draw_colored_polygon(polygon, Color(Palette.INK, 0.58))
