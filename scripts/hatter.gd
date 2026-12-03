class_name Hatter
extends Control
## A kocsma háttere: a kép kitölti a képernyőt (a széleket levágva), a zászlóra pedig
## a játszott állat címere kerül (art/cimer/<állat>.webp), menüben a „P” logó (art/cimer/logo.webp).
## A címerképek 256×256-osak: páratlan oldalhosszú, mipmapes képet a gl_compatibility fehér téglalapnak rajzol.

## A 10 kocsma: kép (art/kocsma/<nev>.webp, 1600×900) és a zászló közepe + mérete a képen
const KOCSMAK: = [
	{ "nev": "bor", "zaszlo": Rect2(463, 85, 76, 90) },        # holdfényes kocsma, vörösbor
	{ "nev": "palinka", "zaszlo": Rect2(96, 98, 110, 125) },   # paprikás pince, pálinka
	{ "nev": "sor", "zaszlo": Rect2(444, 96, 74, 90) },        # sörcsarnok
	{ "nev": "abszint", "zaszlo": Rect2(444, 96, 74, 90) },    # alkimista kocsma
	{ "nev": "whisky", "zaszlo": Rect2(444, 96, 74, 90) },     # havas vadászlak
	{ "nev": "mezsor", "zaszlo": Rect2(444, 96, 74, 90) },     # viking csarnok, mézsör
	{ "nev": "forralt", "zaszlo": Rect2(444, 96, 74, 90) },    # karácsonyi kocsma, forralt bor
	{ "nev": "rum", "zaszlo": Rect2(444, 96, 74, 90) },        # kalózkocsma
	{ "nev": "pezsgo", "zaszlo": Rect2(444, 96, 74, 90) },     # várbeli díszterem, pezsgő
	{ "nev": "almabor", "zaszlo": Rect2(444, 96, 74, 90) },    # gyümölcsöskerti fogadó, almabor
]
var kocsma: = 0:
	set(v):
		v = posmod(v, KOCSMAK.size())
		if v == kocsma and _kep != null:
			return
		kocsma = v
		_kep = Rajz._betolt("res://art/kocsma/" + str(KOCSMAK[kocsma]["nev"]))
		queue_redraw()
var _kep: Texture2D
var _allat: = ""
## A címer külön TextureRect-ben (a _draw-ban rajzolt címer fehér téglalapként jelent meg)
var _cimer: = TextureRect.new()
func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cimer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cimer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cimer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cimer.modulate = Color(1, 1, 1, 0.93)
	add_child(_cimer)
	kocsma = 0
func _process(_d: float) -> void:
	# menüben és lobbiban a ParthLauncher „P” logója, játék közben a játszott állat címere
	var cel: = Rajz.allat if bool(get_parent().get("jatek_fut")) else "logo"
	if cel != _allat:
		_allat = cel
		queue_redraw()
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
func _draw() -> void:
	if _kep == null:
		_cimer.visible = false
		draw_rect(Rect2(Vector2.ZERO, size), Color("2a170b"))
		return
	var ks: = _kep.get_size()
	var arany: = maxf(size.x / ks.x, size.y / ks.y)
	var eltol: = (size - ks * arany) / 2.0
	draw_texture_rect(_kep, Rect2(eltol, ks * arany), false)
	var z: Rect2 = KOCSMAK[kocsma]["zaszlo"]
	_cimer.texture = Rajz._betolt("res://art/cimer/" + _allat)
	_cimer.visible = _cimer.texture != null and z.size.x > 0.0
	# a képen mért zászló-téglalapot (1600×900-as képre) átváltjuk a valódi képméretre
	var m: = ks.x / 1600.0
	_cimer.position = z.position * m * arany + eltol
	_cimer.size = z.size * m * arany
