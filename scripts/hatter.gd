class_name Hatter
extends Control
## A kocsma háttere: a kép kitölti a képernyőt (a széleket levágva), a zászlóra pedig
## a játszott állat címere kerül (art/cimer/<állat>.webp). A képeken a zászló üres.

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
func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	kocsma = 0
func _process(_d: float) -> void:
	if Rajz.allat != _allat:
		_allat = Rajz.allat
		queue_redraw()
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
func _draw() -> void:
	if _kep == null:
		draw_rect(Rect2(Vector2.ZERO, size), Color("2a170b"))
		return
	var ks: = _kep.get_size()
	var arany: = maxf(size.x / ks.x, size.y / ks.y)
	var eltol: = (size - ks * arany) / 2.0
	draw_texture_rect(_kep, Rect2(eltol, ks * arany), false)
	var z: Rect2 = KOCSMAK[kocsma]["zaszlo"]
	var cimer: = Rajz._betolt("res://art/cimer/" + _allat)
	if cimer == null or z.size.x <= 0.0:
		return
	# a képen mért zászló-téglalapot (1600×900-as képre) átváltjuk a valódi képméretre
	var m: = ks.x / 1600.0
	var cel: = Rect2(z.position * m * arany + eltol, z.size * m * arany)
	var cs: = cimer.get_size()
	var illeszt: = minf(cel.size.x / cs.x, cel.size.y / cs.y)
	var meret: = cs * illeszt
	draw_texture_rect(cimer, Rect2(cel.get_center() - meret / 2.0, meret), false, Color(1, 1, 1, 0.93))
