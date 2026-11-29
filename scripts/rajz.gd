class_name Rajz
const SZIN: = [Color("b8342c"), Color("2e63b8"), Color("d9a21b"), Color("3c8f45"),
	Color("8a6a3c"), Color("8a6a3c"), Color("8a4a55")]
const KEPNEV: = ["kard", "varazs", "pajzs", "vedo", "arany1", "arany2", "aranyelet"]
const ELRENDEZES: = [
	[[0.06, 0.06, 0.88]],
	[[0.02, 0.06, 0.62], [0.36, 0.32, 0.62]],
	[[0.22, 0.01, 0.56], [0.01, 0.42, 0.56], [0.43, 0.42, 0.56]]]
static var _kepek: = { }
static func kep(nev: String) -> Texture2D:
	if not _kepek.has(nev):
		_kepek[nev] = load("res://art/%s.webp" % nev)
	return _kepek[nev]
static func doboz(ci: CanvasItem, r: Rect2, szin: Color, keret: = Color(0, 0, 0, 0), vastag: = 0.0, sarok: = 8.0) -> void:
	var s: = StyleBoxFlat.new()
	s.bg_color = szin
	s.set_corner_radius_all(int(sarok))
	if vastag > 0.0:
		s.border_color = keret
		s.set_border_width_all(int(ceil(vastag)))
	s.draw(ci.get_canvas_item(), r)
static func mezo(ci: CanvasItem, r: Rect2, m: Array, alfa: = 1.0) -> void:
	var f: = int(m[0])
	var n: = int(m[1])
	var c: Color = SZIN[f]
	doboz(ci, r.grow(-1), Color(c, alfa), Color(c.darkened(0.45), alfa), maxf(1.0, r.size.x * 0.04), r.size.x * 0.12)
	doboz(ci, r.grow(- r.size.x * 0.1), Color(c.lightened(0.28), alfa * 0.55), Color(0, 0, 0, 0), 0, r.size.x * 0.3)
	var t: = kep(KEPNEV[f])
	for e in ELRENDEZES[clampi(n, 1, 3) - 1 if f < 4 else 0]:
		ci.draw_texture_rect(t, Rect2(r.position + Vector2(e[0], e[1]) * r.size, r.size * float(e[2])), false, Color(1, 1, 1, alfa))
	if f < 4 and r.size.x >= 22:
		var s: = r.size.x * 0.34
		var k: = r.position + r.size - Vector2(s, s) * 0.6
		ci.draw_circle(k, s * 0.5, Color(0.08, 0.05, 0.03, alfa * 0.92), true, -1.0, true)
		var betu: = ThemeDB.fallback_font
		var meret: = int(s * 0.82)
		ci.draw_string(betu, k + Vector2(- s * 0.5, meret * 0.36), str(n), HORIZONTAL_ALIGNMENT_CENTER, s, meret, Color(1, 0.93, 0.7, alfa))
static func lap(ci: CanvasItem, r: Rect2, mezok: Array, alfa: = 1.0) -> void:
	doboz(ci, r.grow(3), Color(0.96, 0.9, 0.76, alfa), Color(0.25, 0.14, 0.06, alfa), 2, 10)
	var m: = r.size / 2.0
	for i in 4:
		mezo(ci, Rect2(r.position + Vector2(Szabaly.eltolas(i)) * m, m), mezok[i], alfa)
static func hatlap(ci: CanvasItem, r: Rect2) -> void:
	doboz(ci, r.grow(3), Color("f0dfb8"), Color("3a210f"), 2, 10)
	doboz(ci, r.grow(-3), Color("6e2418"), Color("d9a21b"), 2, 8)
	ci.draw_texture_rect(kep("arany1"), r.grow(- r.size.x * 0.2), false)
