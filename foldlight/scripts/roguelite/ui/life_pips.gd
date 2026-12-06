extends Control
## Lantern wicks as gold diamonds: filled for remaining health, outlined for
## lost. Turns coral at the same threshold the health label already uses.
const Palette = preload("res://scripts/ui/foldlight_theme.gd")
const PITCH := 28.0

var health: int = 4
var maximum: int = 4


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resize()


func configure(new_health: int, new_maximum: int) -> void:
	new_maximum = maxi(1, new_maximum)
	if new_health == health and new_maximum == maximum:
		return
	health = new_health
	maximum = new_maximum
	_resize()
	queue_redraw()


func get_display_snapshot() -> Dictionary:
	return {"health": health, "maximum": maximum}


func _resize() -> void:
	custom_minimum_size = Vector2(PITCH * float(maximum) - 6.0, 26)


func _draw() -> void:
	var low := health <= ceili(float(maximum) * 0.34)
	var color := Palette.DANGER if low else Palette.GOLD
	for index in maximum:
		var center := Vector2(11.0 + PITCH * float(index), size.y * 0.5)
		var half := 10.0
		var diamond := PackedVector2Array([center + Vector2(0, -half), center + Vector2(half, 0), center + Vector2(0, half), center + Vector2(-half, 0)])
		if index < health:
			draw_colored_polygon(diamond, color)
		else:
			diamond.append(diamond[0])
			draw_polyline(diamond, Color(color, 0.75), 2.0, true)
