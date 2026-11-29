class_name Halott
extends Control
## Kiesés: középen, nagyban a játékos figurájának „halott” képe.
## Ha van megrajzolt kép (art/halott.webp, illetve art/<állat>/halott.webp), azt mutatjuk;
## különben a figura képét szürkén, fejjel lefelé, egy nagy piros X-szel.

const MERET: = Vector2(340, 380)


func _init(ikon: int) -> void:
	size = MERET
	pivot_offset = MERET / 2.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 25
	var kep: = TextureRect.new()
	kep.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kep.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kep.position = Vector2(20, 0)
	kep.size = Vector2(300, 300)
	var rajzolt: = Rajz.halott_kep()
	if rajzolt != null:
		kep.texture = rajzolt
	else:
		kep.texture = Rajz.kep(Rajz.KEPNEV[posmod(ikon, 4)])
		kep.material = Rajz.szurke()
		kep.flip_v = true
	add_child(kep)
	if rajzolt == null:
		var x: = Control.new()
		x.mouse_filter = Control.MOUSE_FILTER_IGNORE
		x.position = kep.position
		x.size = kep.size
		x.draw.connect(func():
			var c: = Color(0.78, 0.1, 0.07, 0.85)
			x.draw_line(Vector2(50, 50), Vector2(250, 250), c, 18.0, true)
			x.draw_line(Vector2(250, 50), Vector2(50, 250), c, 18.0, true))
		add_child(x)
	var l: = Label.new()
	l.text = Nyelv.t("kiestel")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 52)
	l.add_theme_color_override("font_color", Color("ff6b5e"))
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.03, 0.02))
	l.add_theme_constant_override("outline_size", 10)
	l.position = Vector2(0, 300)
	l.size = Vector2(MERET.x, 70)
	add_child(l)
