extends Control
## Desktop Fold readout: stored bullets as a segmented ring around the count.
## Read-only. update_hud passes the player's actual values every frame; the
## dial keeps no gameplay timer of its own.
const Palette = preload("res://scripts/ui/foldlight_theme.gd")
const SEGMENT_LIMIT := 24

var captured: int = 0
var capacity: int = 8
var cooldown: float = 0.0
var focus: float = 1.0
var folding: bool = false
var charge: float = 0.0
var _number_font: Font
var _caption_font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(128, 128)
	_number_font = Palette.heading_font()
	_caption_font = Palette.body_font()


func configure(new_captured: int, new_capacity: int, new_cooldown: float, new_focus: float, new_folding: bool, new_charge: float) -> void:
	new_capacity = maxi(1, new_capacity)
	if new_captured == captured and new_capacity == capacity and is_equal_approx(new_cooldown, cooldown) \
			and is_equal_approx(new_focus, focus) and new_folding == folding and is_equal_approx(new_charge, charge):
		return
	captured = new_captured
	capacity = new_capacity
	cooldown = new_cooldown
	focus = new_focus
	folding = new_folding
	charge = new_charge
	queue_redraw()


func get_display_snapshot() -> Dictionary:
	return {"captured": captured, "capacity": capacity, "cooldown": cooldown, "focus": focus,
		"folding": folding, "charge": charge, "segmented": capacity <= SEGMENT_LIMIT}


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5 - 5.0
	var cooling := cooldown > 0.01
	var fill := Palette.GOLD if folding else Palette.FOLD
	draw_circle(center, radius, Color(Palette.INK, 0.86))
	var ring := radius - 8.0
	var top := -PI * 0.5
	if capacity <= SEGMENT_LIMIT:
		var step := TAU / float(capacity)
		var gap := minf(0.09, step * 0.22)
		for index in capacity:
			var start := top + float(index) * step + gap * 0.5
			var stored := index < captured
			draw_arc(center, ring, start, start + step - gap, 10, Color(fill, 1.0) if stored else Color(Palette.FOLD, 0.30), 8.0, true)
	else:
		draw_arc(center, ring, 0.0, TAU, 72, Color(Palette.FOLD, 0.30), 8.0, true)
		if captured > 0:
			draw_arc(center, ring, top, top + TAU * clampf(float(captured) / float(capacity), 0.0, 1.0), 72, fill, 8.0, true)
	# Focus is the breath Fold spends; a thin inner line shows what is left.
	draw_arc(center, ring - 11.0, top, top + TAU * clampf(focus, 0.0, 1.0), 56, Color(Palette.PAPER, 0.38), 2.0, true)
	if folding and charge > 0.0:
		draw_arc(center, radius + 2.0, top, top + TAU * clampf(charge, 0.0, 1.0), 72, Palette.GOLD, 3.0, true)
	var number := "%.1f" % cooldown if cooling else "%d" % captured
	var number_size := 30 if cooling else 40
	var number_color := Palette.MIST if cooling else (Palette.GOLD if folding else Palette.FOLD)
	var width := _number_font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, number_size).x
	draw_string(_number_font, center + Vector2(-width * 0.5, number_size * 0.30 - 4.0), number, HORIZONTAL_ALIGNMENT_LEFT, -1, number_size, number_color)
	var caption := "回折中" if cooling else "/ %d" % capacity
	var caption_width := _caption_font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	draw_string(_caption_font, center + Vector2(-caption_width * 0.5, 30.0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Palette.MIST)
