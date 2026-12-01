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
## Egységnyi (a tárgy méretéhez mért) koordinátákból képernyőre: középpont, méret, elforgatás
static func _tr(k: Vector2, s: float, szog: float) -> Transform2D:
	return Transform2D(szog, Vector2(s, s), 0.0, k)
## Sima, kerek kontúr a részek köré (egyszerre rajzolva a részek összeolvadnak)
static func _kontur(ci: CanvasItem, reszek: Array, kontur: Color, v: float) -> void:
	for p in reszek:
		for q in Geometry2D.offset_polygon(p, v, Geometry2D.JOIN_ROUND):
			ci.draw_colored_polygon(q, kontur)
			_korvonal(ci, q, kontur, 1.0)
## Kitöltés puha árnyékkal: a jobb alsó perem sötétebb, a test világos
static func _kitolt(ci: CanvasItem, reszek: Array, szin: Color, v: float) -> void:
	for p in reszek:
		ci.draw_colored_polygon(p, szin.darkened(0.2))
	for p in reszek:
		for q in Geometry2D.offset_polygon(p, - v, Geometry2D.JOIN_ROUND):
			var e: = PackedVector2Array()
			for pont in q:
				e.append(pont + Vector2(- v * 0.45, - v * 0.55))
			ci.draw_colored_polygon(e, szin)
## Ívelt vonal (másodfokú Bézier) egységnyi koordinátákban
static func _iv(t: Transform2D, a: Vector2, b: Vector2, c: Vector2, n: = 10) -> PackedVector2Array:
	var p: = PackedVector2Array()
	for i in n + 1:
		var u: = float(i) / n
		p.append(t * a.lerp(b, u).lerp(b.lerp(c, u), u))
	return p
## Lekerekített végű vastag vonal
static func _csik(ci: CanvasItem, p: PackedVector2Array, szin: Color, w: float) -> void:
	ci.draw_polyline(p, szin, w, true)
	ci.draw_circle(p[0], w * 0.5, szin, true, -1.0, true)
	ci.draw_circle(p[p.size() - 1], w * 0.5, szin, true, -1.0, true)
## A dobott tárgy rajza (nincs hozzá kép): sima, kerekített formák, kontúrral és árnyékkal
static func targy(ci: CanvasItem, r: Rect2, nev: String) -> void:
	var k: = r.get_center()
	var s: = r.size.x
	var kontur: = Color(0.16, 0.09, 0.04, 0.95)
	var kv: = maxf(1.5, s * 0.045)
	match nev:
		"tojas":
			var t: = _tr(k, s, -0.25)
			var tojas: = t * _ellipszis(Vector2.ZERO, 0.28, 0.37, 48, 0.28)
			_kontur(ci, [tojas], kontur, kv)
			_kitolt(ci, [tojas], Color("fbf1dc"), kv)
			for pp in [Vector2(0.09, 0.12), Vector2(0.15, -0.03), Vector2(-0.03, 0.22), Vector2(0.03, -0.2)]:
				ci.draw_circle(t * pp, s * 0.02, Color("e6d2aa"), true, -1.0, true)
			ci.draw_colored_polygon(t * _ellipszis(Vector2(-0.11, -0.14), 0.045, 0.085, 20), Color(1, 1, 1, 0.85))
		"konzerv":   # üres konzervdoboz (szemét)
			var t: = _tr(k, s, 0.35)
			var w: = 0.19
			var fent: = -0.25
			var lent: = 0.25
			var ry: = 0.06
			var test: = PackedVector2Array([t * Vector2(- w, fent)])
			for i in 21:
				var sz: = PI - PI * i / 20.0
				test.append(t * Vector2(w * cos(sz), lent + ry * sin(sz)))
			test.append(t * Vector2(w, fent))
			var teto: = t * _ellipszis(Vector2(0, fent), w, ry, 36)
			_kontur(ci, [test, teto], kontur, kv)
			_kitolt(ci, [test], Color("bcc4cc"), kv)
			# piros címke a henger elején
			var cimke: = PackedVector2Array()
			for i in 21:
				var sz: = PI - PI * i / 20.0
				cimke.append(t * Vector2(w * cos(sz), -0.07 + ry * sin(sz)))
			for i in 21:
				var sz: = PI * i / 20.0
				cimke.append(t * Vector2(w * cos(sz) * 0.999, 0.15 + ry * sin(sz)))
			ci.draw_colored_polygon(cimke, Color("c8392b"))
			ci.draw_circle(t * Vector2(0.02, 0.06), s * 0.055, Color("f6e7c4"), true, -1.0, true)
			ci.draw_circle(t * Vector2(0.02, 0.06), s * 0.03, Color("e0a020"), true, -1.0, true)
			for y in [-0.15, 0.2]:
				var bor: = PackedVector2Array()
				for i in 17:
					var sz: = PI - PI * i / 16.0
					bor.append(t * Vector2(w * 0.97 * cos(sz), y + ry * sin(sz)))
				ci.draw_polyline(bor, Color("8f979f"), maxf(1.0, kv * 0.45), true)
			_csik(ci, PackedVector2Array([t * Vector2(-0.13, fent + 0.08), t * Vector2(-0.13, lent - 0.02)]), Color(1, 1, 1, 0.35), s * 0.035)
			_kitolt(ci, [teto], Color("dde2e7"), kv * 0.6)
			_korvonal(ci, t * _ellipszis(Vector2(0, fent + 0.004), w * 0.8, ry * 0.7, 32), Color("9aa2aa"), maxf(1.0, kv * 0.4))
			_korvonal(ci, t * _ellipszis(Vector2(0.07, fent - 0.004), 0.045, 0.02, 16), Color("7f878f"), maxf(1.0, kv * 0.45))
		"szalka":   # halszálka (a fej balra néz)
			var t: = _tr(k, s, -0.12)
			var feher: = Color("f4efe2")
			var fej: = PackedVector2Array()
			for i in 40:
				var sz: = TAU * i / 40.0
				var c: = cos(sz)
				fej.append(t * Vector2(-0.25 + c * 0.17 * (1.0 + 0.3 * maxf(- c, 0.0)), sin(sz) * 0.14 * (1.0 - 0.4 * maxf(- c, 0.0))))
			var farok: = t * PackedVector2Array([Vector2(0.27, 0), Vector2(0.36, -0.07), Vector2(0.43, -0.16), Vector2(0.48, -0.15),
				Vector2(0.45, -0.06), Vector2(0.43, 0), Vector2(0.45, 0.06), Vector2(0.48, 0.15), Vector2(0.43, 0.16), Vector2(0.36, 0.07)])
			var vonalak: Array = []
			var gerinc: = PackedVector2Array()
			for i in 13:
				var x: = -0.12 + 0.42 * i / 12.0
				gerinc.append(t * Vector2(x, 0.012 * sin(i * 0.9)))
			vonalak.append(gerinc)
			for i in 4:
				var x: = -0.04 + i * 0.09
				var h: = 0.17 - i * 0.028
				for jel in [-1.0, 1.0]:
					vonalak.append(_iv(t, Vector2(x, 0), Vector2(x + 0.035, jel * h * 0.6), Vector2(x - 0.035, jel * h)))
			var ws: = s * 0.05
			_kontur(ci, [fej, farok], kontur, kv)
			for v in vonalak:
				_csik(ci, v, kontur, ws + kv * 2.0)
			_kitolt(ci, [fej, farok], feher, kv)
			for v in vonalak:
				_csik(ci, v, feher, ws)
			ci.draw_polyline(_iv(t, Vector2(-0.17, -0.1), Vector2(-0.12, 0), Vector2(-0.17, 0.1)), Color("cfc6b2"), maxf(1.0, kv * 0.6), true)
			ci.draw_circle(t * Vector2(-0.3, -0.035), s * 0.04, kontur, true, -1.0, true)
			ci.draw_circle(t * Vector2(-0.31, -0.045), s * 0.013, Color.WHITE, true, -1.0, true)
		_:   # csont
			var t: = _tr(k, s, -0.4)
			var szar: = PackedVector2Array()
			for i in 13:
				var x: = -0.29 + 0.58 * i / 12.0
				szar.append(t * Vector2(x, -(0.072 - 0.018 * sin(PI * i / 12.0))))
			for i in 13:
				var x: = 0.29 - 0.58 * i / 12.0
				szar.append(t * Vector2(x, 0.072 - 0.018 * sin(PI * i / 12.0)))
			var reszek: Array = [szar]
			for v in [Vector2(-0.3, -0.085), Vector2(-0.3, 0.085), Vector2(0.3, -0.085), Vector2(0.3, 0.085)]:
				reszek.append(t * _ellipszis(v, 0.11, 0.11, 32))
			_kontur(ci, reszek, kontur, kv)
			_kitolt(ci, reszek, Color("f3e6c4"), kv)
			_csik(ci, _iv(t, Vector2(-0.22, -0.045), Vector2(0, -0.02), Vector2(0.22, -0.045)), Color(1, 1, 1, 0.55), s * 0.025)
			ci.draw_circle(t * Vector2(-0.33, -0.12), s * 0.025, Color(1, 1, 1, 0.6), true, -1.0, true)
			ci.draw_circle(t * Vector2(0.27, -0.12), s * 0.025, Color(1, 1, 1, 0.6), true, -1.0, true)
## Becsapódás: loccsanás (tojás), különben puha fényvillanás a tárgy kicsinyített képével
static func loccs(ci: CanvasItem, r: Rect2, nev: String) -> void:
	var k: = r.get_center()
	var R: = r.size.x * 0.5
	if nev == "tojas":
		var folt: = PackedVector2Array()
		for i in 64:
			var sz: float = TAU * i / 64.0
			var h: float = 0.8 + 0.12 * sin(5.0 * sz + 0.7) + 0.06 * sin(9.0 * sz + 2.1)
			folt.append(k + Vector2(cos(sz), sin(sz)) * R * h)
		ci.draw_colored_polygon(folt, Color("fbf6ea", 0.95))
		_korvonal(ci, folt, Color("e8dcc2", 0.8), 1.5)
		for i in 4:
			var sz: float = 0.5 + i * 1.6
			ci.draw_circle(k + Vector2(cos(sz), sin(sz)) * R * 1.05, R * (0.06 + 0.02 * (i % 2)), Color("fbf6ea", 0.95), true, -1.0, true)
		ci.draw_circle(k + Vector2(R * 0.06, - R * 0.04), R * 0.31, Color("e9a012"), true, -1.0, true)
		ci.draw_circle(k + Vector2(R * 0.03, - R * 0.08), R * 0.25, Color("f6c443"), true, -1.0, true)
		ci.draw_circle(k + Vector2(- R * 0.06, - R * 0.15), R * 0.07, Color(1, 1, 0.92, 0.85), true, -1.0, true)
		return
	ci.draw_circle(k, R * 0.8, Color(1, 0.94, 0.7, 0.25), true, -1.0, true)
	ci.draw_circle(k, R * 0.58, Color(1, 0.97, 0.85, 0.4), true, -1.0, true)
	for i in 8:
		var irany: = Vector2.from_angle(TAU * i / 8.0 + 0.3)
		var hossz: = 0.95 if i % 2 == 0 else 0.8
		_csik(ci, PackedVector2Array([k + irany * R * 0.62, k + irany * R * hossz]), Color("fff2c0", 0.9), maxf(2.0, R * 0.07))
	targy(ci, r.grow(- R * 0.4), nev)
