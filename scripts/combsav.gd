class_name CombSav
extends Control
const DB: = 10
var max_value: = 30.0:
	set(v):
		max_value = v
		queue_redraw()
var value: = 30.0:
	set(v):
		value = v
		queue_redraw()
func _init(magassag: = 24.0) -> void:
	custom_minimum_size = Vector2(264, magassag)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var kep: = Rajz.kep("comb")
	var betu: = ThemeDB.fallback_font
	var szam_szeles: = 70.0
	var m: = minf(size.y, (size.x - szam_szeles) / DB)
	var egy: = max_value / DB
	for i in DB:
		var r: = Rect2(i * m, (size.y - m) / 2.0, m, m)
		draw_texture_rect(kep, r, false, Color(0.22, 0.16, 0.13, 0.75))
		var resz: = clampf((value - i * egy) / egy, 0.0, 1.0)
		if resz > 0.0:
			var t: = kep.get_size()
			draw_texture_rect_region(kep, Rect2(r.position, Vector2(m * resz, m)), Rect2(Vector2.ZERO, Vector2(t.x * resz, t.y)))
	var s: = "%d / %d" % [roundi(value), roundi(max_value)]
	var hol: = Vector2(DB * m + 4, size.y / 2.0 + 6)
	draw_string_outline(betu, hol, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0.1, 0.05, 0.02))
	draw_string(betu, hol, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffeec8"))
