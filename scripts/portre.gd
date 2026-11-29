class_name Portre
extends Control
const SZINEK: = [Color("b8342c"), Color("2e63b8"), Color("d9a21b"), Color("3c8f45")]
const KEPEK: = ["kard", "varazs", "pajzs", "vedo"]
var hely: = 0          # a figura (ikon): 0 kard, 1 varázs, 2 pajzs, 3 védő
var soron: = false:
	set(v):
		soron = v
		set_process(v)
		queue_redraw()
var _t: = 0.0
func _init(meret: = 64.0) -> void:
	custom_minimum_size = Vector2(meret, meret * 1.12)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
func _cimer(r: Rect2) -> PackedVector2Array:
	var p: = r.position
	var s: = r.size
	return PackedVector2Array([p, p + Vector2(s.x, 0), p + Vector2(s.x, s.y * 0.68),
		p + Vector2(s.x * 0.5, s.y), p + Vector2(0, s.y * 0.68)])
func _draw() -> void:
	var r: = Rect2(Vector2(4, 4), size - Vector2(8, 8))
	if soron:
		draw_colored_polygon(_cimer(r.grow(4.0 + sin(_t * 4.0) * 1.5)), Color(1.0, 0.82, 0.25, 0.85))
	draw_colored_polygon(_cimer(r), Color("c99a4b"))
	draw_colored_polygon(_cimer(r.grow(-3)), SZINEK[hely % 4].darkened(0.25))
	var m: = r.size.x - 8.0
	draw_texture_rect(Rajz.kep(KEPEK[hely % 4]), Rect2(r.position + Vector2(4, (r.size.y - m) * 0.25), Vector2(m, m)), false)
	var d: = size.x * 0.46
	Rajz.ital(self, Rect2(size - Vector2(d * 0.85, d), Vector2(d, d)), hely)
