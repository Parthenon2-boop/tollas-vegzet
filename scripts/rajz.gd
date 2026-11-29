class_name Rajz
const SZIN: = [Color("b8342c"), Color("2e63b8"), Color("d9a21b"), Color("3c8f45"),
	Color("8a6a3c"), Color("8a6a3c"), Color("8a4a55"), Color("3b2414")]
const KEPNEV: = ["kard", "varazs", "pajzs", "vedo", "arany1", "arany2", "aranyelet"]
const ELRENDEZES: = [
	[[0.06, 0.06, 0.88]],
	[[0.02, 0.06, 0.62], [0.36, 0.32, 0.62]],
	[[0.22, 0.01, 0.56], [0.01, 0.42, 0.56], [0.43, 0.42, 0.56]]]
# A figurák állata. A csirke képei az art/ mappában vannak; a többi állaté az art/<állat>/ mappában
# (kard, varazs, pajzs, vedo, halott – .webp vagy .png). Ha egy kép hiányzik, a csirkéé látszik.
const ALLATOK: = ["csirke", "mosomedve", "macska", "kutya"]
const ITALOK: = ["bor", "palinka", "sor", "abszint"]   # kard: bor, varázs: pálinka, pajzs: sör, védő: abszint
static var allat: = "csirke"
static var _kepek: = { }
static var _szurke: ShaderMaterial = null

static func _betolt(ut: String) -> Texture2D:
	for kit in [".webp", ".png"]:
		if ResourceLoader.exists(ut + kit):
			return load(ut + kit)
	return null

static func kep(nev: String) -> Texture2D:
	var kulcs: = allat + "/" + nev
	if not _kepek.has(kulcs):
		var t: Texture2D = null
		if allat != "csirke" and nev in KEPNEV.slice(0, 4):
			t = _betolt("res://art/%s/%s" % [allat, nev])
		_kepek[kulcs] = t if t != null else _betolt("res://art/" + nev)
	return _kepek[kulcs]

## Az állat kiválasztható-e (megvannak-e a képei)
static func allat_kesz(a: String) -> bool:
	return a == "csirke" or _betolt("res://art/%s/kard" % a) != null

## A kiesett figura megrajzolt képe (ha nincs, null: akkor a Halott maga rak össze egyet)
static func halott_kep() -> Texture2D:
	return _betolt("res://art/halott" if allat == "csirke" else "res://art/%s/halott" % allat)

## Szürkítő anyag (kiesett játékos asztala, halott figura)
static func szurke() -> ShaderMaterial:
	if _szurke == null:
		var sh: = Shader.new()
		sh.code = "shader_type canvas_item;\nvoid fragment() {\n\tfloat g = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));\n\tCOLOR = vec4(vec3(g) * 0.8, COLOR.a);\n}\n"
		_szurke = ShaderMaterial.new()
		_szurke.shader = sh
	return _szurke

## A figurához tartozó ital (ha van rá kép az art/italok/ mappában, azt; különben egyszerű rajz)
static func ital(ci: CanvasItem, r: Rect2, ikon: int) -> void:
	var nev: String = ITALOK[posmod(ikon, 4)]
	var t: = _betolt("res://art/italok/" + nev)
	if t != null:
		ci.draw_texture_rect(t, r, false)
		return
	var p: = r.position
	var s: = r.size
	var kontur: = Color(0.12, 0.07, 0.03, 0.95)
	var uveg: = Color(0.92, 0.96, 1.0, 0.6)
	match nev:
		"bor":
			ci.draw_circle(p + s * Vector2(0.5, 0.34), s.x * 0.25, Color("7a0f1c"), true, -1.0, true)
			ci.draw_circle(p + s * Vector2(0.5, 0.34), s.x * 0.25, kontur, false, 1.5, true)
			ci.draw_line(p + s * Vector2(0.5, 0.59), p + s * Vector2(0.5, 0.88), kontur, 2.0, true)
			ci.draw_line(p + s * Vector2(0.3, 0.9), p + s * Vector2(0.7, 0.9), kontur, 2.5, true)
		"sor":
			var korso: = Rect2(p + s * Vector2(0.16, 0.3), s * Vector2(0.5, 0.62))
			ci.draw_rect(korso, Color("e8a21c"))
			ci.draw_rect(korso, kontur, false, 1.5)
			for k in 3:
				ci.draw_circle(p + s * Vector2(0.22 + k * 0.19, 0.3), s.x * 0.12, Color("fff6e0"), true, -1.0, true)
			ci.draw_arc(p + s * Vector2(0.66, 0.6), s.x * 0.16, - PI / 2.0, PI / 2.0, 12, kontur, 2.5, true)
		"palinka":
			var pohar: = PackedVector2Array([p + s * Vector2(0.28, 0.32), p + s * Vector2(0.72, 0.32), p + s * Vector2(0.64, 0.9), p + s * Vector2(0.36, 0.9)])
			ci.draw_colored_polygon(pohar, uveg)
			ci.draw_colored_polygon(PackedVector2Array([p + s * Vector2(0.31, 0.5), p + s * Vector2(0.69, 0.5), p + s * Vector2(0.64, 0.9), p + s * Vector2(0.36, 0.9)]), Color("f3d36b"))
			pohar.append(pohar[0])
			ci.draw_polyline(pohar, kontur, 1.5, true)
		"abszint":
			var pohar: = PackedVector2Array([p + s * Vector2(0.22, 0.3), p + s * Vector2(0.78, 0.3), p + s * Vector2(0.62, 0.9), p + s * Vector2(0.38, 0.9)])
			ci.draw_colored_polygon(pohar, uveg)
			ci.draw_colored_polygon(PackedVector2Array([p + s * Vector2(0.27, 0.45), p + s * Vector2(0.73, 0.45), p + s * Vector2(0.62, 0.9), p + s * Vector2(0.38, 0.9)]), Color("7fe04a"))
			pohar.append(pohar[0])
			ci.draw_polyline(pohar, kontur, 1.5, true)
			ci.draw_line(p + s * Vector2(0.12, 0.27), p + s * Vector2(0.88, 0.27), Color("c9ccd2"), 2.5, true)
			ci.draw_rect(Rect2(p + s * Vector2(0.42, 0.18), s * Vector2(0.16, 0.08)), Color("fdfdfd"))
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
	if f == Szabaly.URES:
		# üres mező: sima sötétbarna négyzet, minta nélkül (a kerete olyan, mint a többi mezőé)
		doboz(ci, r.grow(-1), Color(c, alfa), Color(c.darkened(0.45), alfa), maxf(1.0, r.size.x * 0.04), r.size.x * 0.12)
		return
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
## Amit a kiesett játékos a többiekre dobálhat (csak látvány): állatonként más
const DOBNIVALO: = { "csirke": "tojas", "mosomedve": "konzerv", "macska": "szalka", "kutya": "csont" }
static func dobnivalo() -> String:
	return str(DOBNIVALO.get(allat, "tojas"))
static func _ellipszis(k: Vector2, rx: float, ry: float, pontok: = 20, tojasos: = 0.0) -> PackedVector2Array:
	var p: = PackedVector2Array()
	for i in pontok:
		var sz: float = TAU * i / pontok
		var y: = sin(sz)
		# tojasos > 0: felül keskenyebb (tojás alak)
		var x: = cos(sz) * rx * (1.0 - tojasos * clampf(- y, 0.0, 1.0))
		p.append(k + Vector2(x, y * ry))
	return p
static func _korvonal(ci: CanvasItem, p: PackedVector2Array, szin: Color, vastag: float) -> void:
	var zart: = p.duplicate()
	zart.append(p[0])
	ci.draw_polyline(zart, szin, vastag, true)
## A dobott tárgy egyszerű rajza (nincs hozzá kép)
static func targy(ci: CanvasItem, r: Rect2, nev: String) -> void:
	var k: = r.get_center()
	var s: = r.size.x
	var kontur: = Color(0.12, 0.07, 0.03, 0.95)
	match nev:
		"tojas":
			var t: = _ellipszis(k, s * 0.3, s * 0.4, 24, 0.25)
			ci.draw_colored_polygon(t, Color("fbf3e0"))
			_korvonal(ci, t, kontur, 2.0)
			ci.draw_circle(k + Vector2(- s * 0.1, - s * 0.14), s * 0.06, Color(1, 1, 1, 0.9), true, -1.0, true)
		"konzerv":   # horpadt, üres konzervdoboz (szemét)
			var test: = PackedVector2Array([k + Vector2(- s * 0.22, - s * 0.3), k + Vector2(s * 0.22, - s * 0.3),
				k + Vector2(s * 0.22, - s * 0.04), k + Vector2(s * 0.13, s * 0.06), k + Vector2(s * 0.22, s * 0.16),
				k + Vector2(s * 0.22, s * 0.32), k + Vector2(- s * 0.22, s * 0.32)])
			ci.draw_colored_polygon(test, Color("a9b0b8"))
			ci.draw_rect(Rect2(k + Vector2(- s * 0.22, - s * 0.16), Vector2(s * 0.3, s * 0.2)), Color("c0392b"))
			_korvonal(ci, test, kontur, 1.5)
			var teto: = _ellipszis(k + Vector2(0, - s * 0.3), s * 0.22, s * 0.07, 16)
			ci.draw_colored_polygon(teto, Color("d5dadf"))
			_korvonal(ci, teto, kontur, 1.5)
			ci.draw_line(k + Vector2(- s * 0.06, - s * 0.32), k + Vector2(s * 0.3, - s * 0.46), Color("8e959c"), 2.5, true)
		"szalka":
			var feher: = Color("f4efe2")
			var fej: = PackedVector2Array([k + Vector2(- s * 0.46, 0), k + Vector2(- s * 0.26, - s * 0.15), k + Vector2(- s * 0.26, s * 0.15)])
			var farok: = PackedVector2Array([k + Vector2(s * 0.3, 0), k + Vector2(s * 0.46, - s * 0.15), k + Vector2(s * 0.46, s * 0.15)])
			for vastag in [5.0, 2.5]:
				var sz: Color = kontur if vastag > 3.0 else feher
				ci.draw_line(k + Vector2(- s * 0.3, 0), k + Vector2(s * 0.34, 0), sz, vastag, true)
				for i in 4:
					var x: float = - s * 0.16 + i * s * 0.12
					ci.draw_line(k + Vector2(x, 0), k + Vector2(x - s * 0.06, - s * 0.16), sz, vastag * 0.7, true)
					ci.draw_line(k + Vector2(x, 0), k + Vector2(x - s * 0.06, s * 0.16), sz, vastag * 0.7, true)
			for p in [fej, farok]:
				ci.draw_colored_polygon(p, feher)
				_korvonal(ci, p, kontur, 1.5)
			ci.draw_circle(k + Vector2(- s * 0.33, - s * 0.03), s * 0.025, kontur, true, -1.0, true)
		_:   # csont
			var szin: = Color("f1e6c8")
			var vege: = [Vector2(- s * 0.3, - s * 0.08), Vector2(- s * 0.3, s * 0.08), Vector2(s * 0.3, - s * 0.08), Vector2(s * 0.3, s * 0.08)]
			for v in vege:
				ci.draw_circle(k + v, s * 0.12, kontur, true, -1.0, true)
			ci.draw_rect(Rect2(k + Vector2(- s * 0.3, - s * 0.09), Vector2(s * 0.6, s * 0.18)), kontur)
			for v in vege:
				ci.draw_circle(k + v, s * 0.1, szin, true, -1.0, true)
			ci.draw_rect(Rect2(k + Vector2(- s * 0.3, - s * 0.07), Vector2(s * 0.6, s * 0.14)), szin)
## Becsapódás: loccsanás (tojás), különben ütés-csillag a tárgy kicsinyített képével
static func loccs(ci: CanvasItem, r: Rect2, nev: String) -> void:
	var k: = r.get_center()
	var R: = r.size.x * 0.5
	if nev == "tojas":
		var folt: = PackedVector2Array()
		for i in 16:
			var sz: float = TAU * i / 16.0
			var h: float = (0.95 if i % 2 == 0 else 0.62) * (0.85 + 0.15 * sin(i * 1.7))
			folt.append(k + Vector2(cos(sz), sin(sz)) * R * h)
		ci.draw_colored_polygon(folt, Color("fbf6ea", 0.95))
		for i in 3:
			var sz: float = 0.8 + i * 2.1
			ci.draw_circle(k + Vector2(cos(sz), sin(sz)) * R * 1.08, R * 0.07, Color("fbf6ea", 0.95), true, -1.0, true)
		ci.draw_circle(k + Vector2(R * 0.06, - R * 0.04), R * 0.3, Color("f2b318"), true, -1.0, true)
		ci.draw_circle(k + Vector2(- R * 0.04, - R * 0.13), R * 0.08, Color(1, 1, 0.9, 0.75), true, -1.0, true)
		return
	for i in 10:
		var irany: = Vector2.from_angle(TAU * i / 10.0 + 0.3)
		ci.draw_line(k + irany * R * 0.5, k + irany * R * (0.95 if i % 2 == 0 else 0.78), Color("fff2c0", 0.9), 3.0, true)
	targy(ci, r.grow(- R * 0.45), nev)
