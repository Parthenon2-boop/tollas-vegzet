extends Control
const VERZIO: = "1.6.2"
# Asztal elrendezése (1280×720): középen a saját asztal és a kínálat, két oldalt az ellenfelek.
const KIN_M: = 112.0
const KIN_X: = 360.0
const KIN_Y: = 10.0
const KIN_D: = 136.0
const PAKLI_X: = KIN_X + 3 * KIN_D
const KEZ_M: = 150.0
const KEZ_HELY: = Vector2(1135, 160)
var a: Dictionary = { }
var helyek: Array = []
var mod: = ""
var en: = 0
var jatek_fut: = false
var szunet: = false
var _lap: Control
var _hatter: Hatter
var _sajat_portre: Portre
var _forg: = 0
var _gep_t: = 0.0
var _kor_t: = 0.0
var _kor_jel: = Vector2i(-1, -1)
var _fejlec_jel: = Vector2i(-1, -1)   # (kör, egész másodperc): a fejléc csak ennek változásakor íródik újra
var _idozito_jel: = -1
var _sziv_t: = 0.0
var _latott: = { }
var _gazda_csend: = 0.0
var _korido: = 0
var _naplo: Array = []
var _stat_kesz: = false
var _erintos: = false
var _fejlec: Label
var _idozito: Label
var _uzenet: Label
var _sajat_tabla: Tabla
var _sajat_info: RichTextLabel
var _sajat_sav: CombSav
var _naplo_cimke: Label
var _kez: LapGomb
var _forgat_gomb: Button
var _ellenfelek: = { }
var _kinalat: Array[LapGomb] = []
var _pakli_gomb: LapGomb
var _pakli_cimke: Label
var _fedo: Control
var _alap: Control
var _anim: = 0.0
var _tartott: Repulo
var _gep_terv: = { }
var _gep_var: = 1.0
var _halal_latva: = false
var _jottem: = false
var _lobbi_allat: = "csirke"   # vendégként: a gazda által választott állat
var _dobas_kesz: = 0          # mikortól dobhat újra a kiesett játékos (ms)
var _utolso_kocsma: = -1     # az előző meccs kocsmája (a következő biztosan más lesz)
const DOBAS_SZUNET: = 4000
var _vissza: = Callable()      # mit tegyen az Android vissza gombja a menükben (üres: kilépés)
func _ready() -> void:
	_erintos = DisplayServer.is_touchscreen_available()
	_fekvo_jelzes()
	theme = _tema()
	var hatter: = Hatter.new()
	_hatter = hatter
	add_child(hatter)
	hatter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Halo.uzenet.connect(_halo_uzenet)
	Halo.allapot_valtozott.connect(_halo_allapot)
	_teljes_kepernyo()
	_fomenu()
	var args: = OS.get_cmdline_user_args()
	for p in args:
		if p.begins_with("--proba-gazda=") or p.begins_with("--proba-vendeg="):
			_halo_proba(p.get_slice("=", 1), p.begins_with("--proba-gazda="))
		if p.begins_with("--kep="):
			_kepernyokep(p.trim_prefix("--kep="), args)
## Telefonon állítva túl kicsi lenne minden: ilyenkor egy takaró kéri, hogy fordítsák fekvőbe
func _fekvo_jelzes() -> void:
	var reteg: = CanvasLayer.new()
	reteg.layer = 100
	add_child(reteg)
	var fedo: = ColorRect.new()
	fedo.color = Color(0.08, 0.05, 0.03, 0.96)
	fedo.mouse_filter = Control.MOUSE_FILTER_STOP
	reteg.add_child(fedo)
	var l: = Label.new()
	l.text = Nyelv.t("forditsd")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 64)
	l.add_theme_color_override("font_color", Color("ffcf5a"))
	fedo.add_child(l)
	var igazit: = func() -> void:
		var m: = get_viewport().get_visible_rect().size
		fedo.position = Vector2.ZERO
		fedo.size = m
		l.position = Vector2(40, 0)
		l.size = Vector2(m.x - 80, m.y)
		reteg.visible = m.y > m.x * 1.05
	get_viewport().size_changed.connect(igazit)
	igazit.call()
func _stilus(szin: Color, keret: Color, sarok: = 10) -> StyleBoxFlat:
	var s: = StyleBoxFlat.new()
	s.bg_color = szin
	s.border_color = keret
	s.set_border_width_all(2)
	s.set_corner_radius_all(sarok)
	s.set_content_margin_all(8)
	return s
func _tema() -> Theme:
	var t: = Theme.new()
	t.default_font_size = 18
	for osztaly in["Button", "OptionButton"]:
		t.set_stylebox("normal", osztaly, _stilus(Color("5a3218"), Color("c99a4b")))
		t.set_stylebox("hover", osztaly, _stilus(Color("7a4520"), Color("ffd98a")))
		t.set_stylebox("pressed", osztaly, _stilus(Color("3c200f"), Color("ffd98a")))
		t.set_stylebox("disabled", osztaly, _stilus(Color("3a2c22", 0.8), Color("6b5a45")))
		t.set_stylebox("focus", osztaly, StyleBoxEmpty.new())
		t.set_color("font_color", osztaly, Color("ffeec8"))
	t.set_stylebox("panel", "PanelContainer", _stilus(Color(0.11, 0.07, 0.04, 0.88), Color("a87c3c"), 14))
	t.set_stylebox("normal", "LineEdit", _stilus(Color("24160c"), Color("8a6a3c"), 8))
	t.set_color("font_color", "Label", Color("ffeec8"))
	t.set_color("default_color", "RichTextLabel", Color("ffeec8"))
	return t
func _uj_kepernyo() -> Control:
	_hatter.kocsma = 0
	if _lap:
		_lap.queue_free()
	_fedo = null
	_lap = Control.new()
	_lap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lap)
	_lap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vissza = _fomenu   # a menük „Vissza” gombja is ide visz; a főmenü üresre állítja (ott a vissza kilép)
	return _lap
## Android vissza gomb (a project.godot-ban quit_on_go_back=false, különben azonnal kilépne):
## játékban szünetmenü (ha nyitva van: bezárja), menükben egy képernyővel vissza, a főmenüben kilépés
func _notification(mi: int) -> void:
	if mi == NOTIFICATION_WM_GO_BACK_REQUEST:
		_vissza_gomb()
func _vissza_gomb() -> void:
	if jatek_fut and not a.is_empty():
		if a["vege"]:
			_fomenu()
		elif szunet:
			_fedo_zar()
		elif _fedo == null:
			_szunet_menu()
	elif _vissza.is_valid():
		_vissza.call()
	elif not OS.has_feature("web"):
		get_tree().quit()
func _panel(szulo: Control, szelesseg: = 460.0) -> VBoxContainer:
	var k: = CenterContainer.new()
	szulo.add_child(k)
	k.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p: = PanelContainer.new()
	k.add_child(p)
	var m: = MarginContainer.new()
	for o in["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(o, 14)
	p.add_child(m)
	var v: = VBoxContainer.new()
	v.custom_minimum_size.x = szelesseg
	v.add_theme_constant_override("separation", 8)
	m.add_child(v)
	return v
func _cimke(szulo: Node, szoveg: String, meret: = 18, kozepre: = true) -> Label:
	var l: = Label.new()
	l.text = szoveg
	l.add_theme_font_size_override("font_size", meret)
	if kozepre:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	l.add_theme_constant_override("outline_size", 4)
	szulo.add_child(l)
	return l
func _gomb(szulo: Node, szoveg: String, mit: Callable) -> Button:
	var b: = Button.new()
	b.text = szoveg
	b.custom_minimum_size.y = 42
	b.pressed.connect(func():
		Hang.szol("lap", 1.3)
		mit.call())
	szulo.add_child(b)
	return b
func _sor(szulo: Node, felirat: String, elem: Control) -> void:
	var h: = HBoxContainer.new()
	szulo.add_child(h)
	var l: = _cimke(h, felirat, 18, false)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	elem.custom_minimum_size.x = maxf(elem.custom_minimum_size.x, 220)
	h.add_child(elem)
func _valaszto(elemek: Array, kivalasztott: int) -> OptionButton:
	var o: = OptionButton.new()
	for e in elemek:
		o.add_item(str(e))
	o.select(kivalasztott)
	return o
func _porgeto(also: int, felso: int, ertek: int) -> SpinBox:
	var s: = SpinBox.new()
	s.min_value = also
	s.max_value = felso
	s.value = ertek
	return s
static func _ido_szoveg(mp: float) -> String:
	var s: = int(mp)
	if s >= 3600:
		return "%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60]
	return "%02d:%02d" % [s / 60, s % 60]
func _fomenu(hiba: = "") -> void:
	Rajz.allat = "csirke"
	jatek_fut = false
	a = { }
	mod = ""
	Halo.bezar()
	var v: = _panel(_uj_kepernyo(), 380)
	_vissza = Callable()
	_cimke(v, "ÁLLATI BALHÉ", 46).add_theme_color_override("font_color", Color("ffcf5a"))
	_cimke(v, Nyelv.t("alcim"), 16)
	var h: = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	for n in["kard", "varazs", "pajzs", "vedo"]:
		var t: = TextureRect.new()
		t.texture = Rajz.kep(n)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.custom_minimum_size = Vector2(86, 86)
		h.add_child(t)
	if hiba != "":
		var l: = _cimke(v, hiba, 16)
		l.add_theme_color_override("font_color", Color("ff8a70"))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var szb: = _gomb(v, Nyelv.t("szabaly"), _szabaly_menu)
	szb.add_theme_stylebox_override("normal", _stilus(Color("8a5a12"), Color("ffe27a")))
	if not Adat.mentett_jatek().is_empty():
		_gomb(v, Nyelv.t("folytat"), _folytat)
	_gomb(v, Nyelv.t("uj"), _uj_jatek_menu)
	_gomb(v, Nyelv.t("online"), _online_menu)
	_gomb(v, Nyelv.t("stat"), _stat_menu)
	_gomb(v, Nyelv.t("beall"), _beall_menu)
	if not OS.has_feature("web"):
		_gomb(v, Nyelv.t("kilep"), func(): get_tree().quit())
	_cimke(v, "v" + VERZIO, 12)
	Hang.csirke(0.2)
func _jatekszabaly_mezok(v: VBoxContainer) -> Dictionary:
	# két oszlopban (felirat, mező, felirat, mező), hogy a várószobában se lógjon le semmi
	var racs: = GridContainer.new()
	racs.columns = 4
	racs.add_theme_constant_override("h_separation", 12)
	racs.add_theme_constant_override("v_separation", 6)
	v.add_child(racs)
	var mezo_sor: = func(_x: Node, felirat: String, elem: Control) -> void:
		var l: = _cimke(racs, felirat, 16, false)
		l.custom_minimum_size.x = 210
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		elem.custom_minimum_size.x = maxf(elem.custom_minimum_size.x, 180)
		racs.add_child(elem)
	var elet: = _porgeto(Szabaly.ELET_MIN, Szabaly.ELET_MAX, int(Adat.beall["elet"]))
	mezo_sor.call(v, Nyelv.t("elet"), elet)
	var toltes: = _porgeto(0, 5, int(Adat.beall["toltes"]))
	mezo_sor.call(v, Nyelv.t("toltes"), toltes)
	var idok: = [0, 30, 60, 90]
	var korido: = _valaszto(idok.map(func(i): return Nyelv.t("nincs") if i == 0 else Nyelv.t("mp", [i])),
		maxi(0, idok.find(int(Adat.beall["korido"]))))
	mezo_sor.call(v, Nyelv.t("korido"), korido)
	var szint: = _valaszto([Nyelv.t("szint0"), Nyelv.t("szint1"), Nyelv.t("szint2")], clampi(int(Adat.beall["szint"]), 0, 2))
	mezo_sor.call(v, Nyelv.t("szint"), szint)
	var kezdes_lista: Array = [Nyelv.t("kocka")]
	for i in Szabaly.MAX_JATEKOS:
		kezdes_lista.append(Nyelv.t("hely", [i + 1]))
	var kezdes: = _valaszto(kezdes_lista, clampi(int(Adat.beall["kezdes"]), 0, Szabaly.MAX_JATEKOS))
	mezo_sor.call(v, Nyelv.t("kezdes"), kezdes)
	# nagy, jól látható be/ki kapcsoló (a CheckButton csúszkája túl kicsi volt)
	var segit: = Button.new()
	segit.toggle_mode = true
	segit.custom_minimum_size = Vector2(180, 40)
	var segit_kinez: = func(be: bool) -> void:
		segit.text = Nyelv.t("be") if be else Nyelv.t("ki")
		var st: = _stilus(Color("2f6b2a") if be else Color("6b2a22"), Color("ffd98a"))
		for allapot in ["normal", "hover", "pressed", "hover_pressed"]:
			segit.add_theme_stylebox_override(allapot, st)
	segit.button_pressed = bool(Adat.beall["segit"])
	segit_kinez.call(segit.button_pressed)
	segit.toggled.connect(func(be: bool): segit_kinez.call(be))
	mezo_sor.call(v, Nyelv.t("segit"), segit)
	var allat: = OptionButton.new()
	for i in Rajz.ALLATOK.size():
		var kesz: = Rajz.allat_kesz(Rajz.ALLATOK[i])
		allat.add_item(Nyelv.t("allat_" + Rajz.ALLATOK[i]) + ("" if kesz else " " + Nyelv.t("hamarosan")))
		allat.set_item_disabled(i, not kesz)
	var allat_i: = Rajz.ALLATOK.find(str(Adat.beall["allat"]))
	allat.select(allat_i if allat_i >= 0 and Rajz.allat_kesz(str(Adat.beall["allat"])) else 0)
	mezo_sor.call(v, Nyelv.t("allat"), allat)
	var ment: = func():
		Adat.beall["segit"] = segit.button_pressed
		Adat.beall["allat"] = Rajz.ALLATOK[allat.selected]
		Adat.beall["szint"] = szint.selected
		Adat.beall["kezdes"] = kezdes.selected
		elet.apply()
		toltes.apply()
		Adat.beall["elet"] = int(elet.value)
		Adat.beall["toltes"] = int(toltes.value)
		Adat.beall["korido"] = idok[korido.selected]
		Adat.ment_beall()
	return { "ment": ment, "allat": allat }
## A menükben a beállított állat figurái látszanak (ha megvannak a képei)
func _menu_allat() -> String:
	var al: = str(Adat.beall["allat"])
	return al if Rajz.allat_kesz(al) else "csirke"
func _ikon_valaszto(kivalasztott: int) -> OptionButton:
	var o: = OptionButton.new()
	for k in 4:
		o.add_icon_item(Rajz.kep(Rajz.KEPNEV[k]), "")
	o.add_theme_constant_override("icon_max_width", 30)
	o.get_popup().add_theme_constant_override("icon_max_width", 40)
	o.select(posmod(kivalasztott, 4))
	o.custom_minimum_size.x = 70
	return o
## Az első szabad figura (a kívánt, ha még senkié); kiveve: ennek a helynek a mostanija nem számít
func _szabad_ikon(kivant: int, kiveve: = -1) -> int:
	var foglalt: = []
	for i in helyek.size():
		if i != kiveve:
			foglalt.append(int(helyek[i].get("ikon", -1)))
	if not (kivant in foglalt):
		return kivant
	for k in 4:
		if not (k in foglalt):
			return k
	return kivant
func _uj_jatek_menu() -> void:
	Rajz.allat = _menu_allat()
	var v: = _panel(_uj_kepernyo(), 860)
	_cimke(v, Nyelv.t("uj"), 30)
	var sorok: Array = []
	for i in Szabaly.MAX_JATEKOS:
		var h: = HBoxContainer.new()
		v.add_child(h)
		var l: = _cimke(h, Nyelv.t("hely", [i + 1]), 18, false)
		l.custom_minimum_size.x = 100
		var tipus: = _valaszto([Nyelv.t("ures"), Nyelv.t("ember"), Nyelv.t("gep")], [1, 2, 0, 0][i])
		tipus.custom_minimum_size.x = 150
		tipus.disabled = i == 0
		h.add_child(tipus)
		var nev: = LineEdit.new()
		nev.max_length = 16
		nev.text = Adat.nev() if i == 0 else["", "Kotkoda", "Tarajos", "Pipi néni"][i]
		nev.placeholder_text = "%s %d" % [Nyelv.t("jatekos"), i + 1]
		nev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(nev)
		var sajat_ikon: = posmod(int(Adat.beall["ikon"]), 4)
		var tobbi: Array = [0, 1, 2, 3].filter(func(k): return k != sajat_ikon)
		var ikon: = _ikon_valaszto(sajat_ikon if i == 0 else int(tobbi[i - 1]))
		h.add_child(ikon)
		sorok.append([tipus, nev, ikon])
	var szab: = _jatekszabaly_mezok(v)
	# állatváltáskor a figuraválasztók képei is az új állatéi lesznek
	szab["allat"].item_selected.connect(func(idx: int):
		Rajz.allat = Rajz.ALLATOK[idx]
		for sor in sorok:
			var o: OptionButton = sor[2]
			for k in 4:
				o.set_item_icon(k, Rajz.kep(Rajz.KEPNEV[k])))
	_gomb(v, Nyelv.t("indit"), func():
		szab["ment"].call()
		var uj: Array = []
		for i in sorok.size():
			var t: int = sorok[i][0].selected
			if t == 0:
				continue
			var n: String = sorok[i][1].text.strip_edges()
			if n == "":
				n = "%s %d" % [Nyelv.t("jatekos"), i + 1]
			uj.append({ "tipus": "ember" if t == 1 else "gep", "nev": n, "azon": "", "ikon": sorok[i][2].selected })
		if uj.size() < 2:
			return
		Adat.beall["ikon"] = sorok[0][2].selected
		if sorok[0][1].text.strip_edges() != "":
			Adat.beall["nev"] = sorok[0][1].text.strip_edges()
			Adat.ment_beall()
		mod = "helyi"
		helyek = uj
		_indit_uj())
	_gomb(v, Nyelv.t("vissza"), _fomenu)
func _beall_menu() -> void:
	var v: = _panel(_uj_kepernyo(), 520)
	_cimke(v, Nyelv.t("beall"), 30)
	var nev: = LineEdit.new()
	nev.max_length = 16
	nev.text = str(Adat.beall["nev"])
	nev.text_changed.connect(func(s): Adat.beall["nev"] = s ; Adat.ment_beall())
	_sor(v, Nyelv.t("nev"), nev)
	var ny: = _valaszto(Nyelv.NEVEK, maxi(0, Nyelv.NYELVEK.find(Nyelv.aktualis)))
	ny.item_selected.connect(func(i):
		Nyelv.aktualis = Nyelv.NYELVEK[i]
		Adat.beall["nyelv"] = Nyelv.aktualis
		Adat.ment_beall()
		_beall_menu())
	_sor(v, Nyelv.t("nyelv"), ny)
	for par in[["zene", "zene"], ["hangok", "hang"]]:
		var s: = HSlider.new()
		s.max_value = 1.0
		s.step = 0.05
		s.value = float(Adat.beall[par[1]])
		var k: String = par[1]
		s.value_changed.connect(func(x):
			Adat.beall[k] = x
			Adat.ment_beall()
			Hang.hangero()
			if k == "hang":
				Hang.csirke())
		_sor(v, Nyelv.t(par[0]), s)
	var tk: = CheckButton.new()
	tk.button_pressed = bool(Adat.beall["teljes"])
	tk.toggled.connect(func(x):
		Adat.beall["teljes"] = x
		Adat.ment_beall()
		_teljes_kepernyo())
	_sor(v, Nyelv.t("teljes"), tk)
	_gomb(v, Nyelv.t("vissza"), _fomenu)
func _teljes_kepernyo() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var kell: = bool(Adat.beall["teljes"])
	var most: = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if kell != most:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if kell else DisplayServer.WINDOW_MODE_WINDOWED)
func _stat_menu(biztos: = false) -> void:
	var v: = _panel(_uj_kepernyo(), 520)
	_cimke(v, Nyelv.t("stat"), 30)
	_cimke(v, Nyelv.t("s_megj"), 14).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var s: = Adat.stat
	for par in[["s_jatszott", "jatszott"], ["s_nyert", "nyert"], ["s_sebzes", "sebzes"], ["s_legnagyobb", "legnagyobb"],
		["s_lapok", "lapok"], ["s_arany", "arany"], ["s_toltes", "toltes"]]:
		_sor(v, Nyelv.t(par[0]), _ertek_cimke(str(int(s[par[1]]))))
	_sor(v, Nyelv.t("s_ido"), _ertek_cimke(_ido_szoveg(s["ido"])))
	_sor(v, Nyelv.t("s_leggyorsabb"), _ertek_cimke("–" if s["leggyorsabb"] <= 0.0 else _ido_szoveg(s["leggyorsabb"])))
	_cimek_resz(v)
	_gomb(v, Nyelv.t("s_biztos" if biztos else "s_torol"), func():
		if biztos:
			Adat.stat_torol()
		_stat_menu(not biztos))
	_gomb(v, Nyelv.t("vissza"), _fomenu)
## Címek a statisztika alatt: a megszerzettek színesen, a következőhöz haladássáv, és melyik látsszon a várószobában
func _cimek_resz(v: VBoxContainer) -> void:
	v.add_child(HSeparator.new())
	_cimke(v, Nyelv.t("cimek"), 20)
	var racs: = GridContainer.new()
	racs.columns = 3
	racs.add_theme_constant_override("h_separation", 6)
	racs.add_theme_constant_override("v_separation", 4)
	v.add_child(racs)
	var nyitott: = Adat.cim_nyitott()
	for ci in Adat.CIMEK.size():
		var c: Dictionary = Adat.CIMEK[ci]
		var meg: = ci < nyitott
		var doboz: = PanelContainer.new()
		var st: = _stilus(Color(c["szin"], 0.2) if meg else Color(0.15, 0.1, 0.07, 0.6), c["szin"] if meg else Color("5a4a38"), 8)
		st.set_content_margin_all(4)
		doboz.add_theme_stylebox_override("panel", st)
		doboz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		doboz.tooltip_text = Nyelv.t("cim_feltetel", [c["gyozelem"]])
		racs.add_child(doboz)
		var l: = _cimke(doboz, Nyelv.t(c["kulcs"]) if meg else "%s  (%d)" % [Nyelv.t(c["kulcs"]), c["gyozelem"]], 14)
		l.add_theme_color_override("font_color", c["szin"] if meg else Color("8a7a66"))
	var nyert: = int(Adat.stat["nyert"])
	if nyitott < Adat.CIMEK.size():
		var kov: Dictionary = Adat.CIMEK[nyitott]
		var elozo: int = 0 if nyitott == 0 else Adat.CIMEK[nyitott - 1]["gyozelem"]
		var h: = HBoxContainer.new()
		v.add_child(h)
		var l: = _cimke(h, Nyelv.t("cim_kov", [Nyelv.t(kov["kulcs"]), nyert, kov["gyozelem"]]), 14, false)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sav: = ProgressBar.new()
		sav.show_percentage = false
		sav.custom_minimum_size = Vector2(160, 14)
		sav.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sav.min_value = elozo
		sav.max_value = kov["gyozelem"]
		sav.value = nyert
		var tele: = StyleBoxFlat.new()
		tele.bg_color = kov["szin"]
		tele.set_corner_radius_all(5)
		sav.add_theme_stylebox_override("fill", tele)
		sav.add_theme_stylebox_override("background", _stilus(Color("24160c"), Color("5a4a38"), 5))
		h.add_child(sav)
	else:
		_cimke(v, Nyelv.t("cim_mind"), 14).add_theme_color_override("font_color", Adat.CIMEK.back()["szin"])
	if nyitott > 0:
		var lista: Array = [Nyelv.t("cim_legjobb"), Nyelv.t("cim_nincs")]
		for ci in nyitott:
			lista.append(Nyelv.t(Adat.CIMEK[ci]["kulcs"]))
		var most: = int(Adat.beall["cim"])
		var valaszto: = _valaszto(lista, 1 if most == Adat.CIM_NINCS else (most + 2 if most >= 0 and most < nyitott else 0))
		valaszto.item_selected.connect(func(idx: int):
			Adat.beall["cim"] = [Adat.CIM_LEGJOBB, Adat.CIM_NINCS][idx] if idx < 2 else idx - 2
			Adat.ment_beall())
		_sor(v, Nyelv.t("cim_mutat"), valaszto)
## Rövid felugró értesítés a képernyő tetején (pl. új cím); a képernyőváltást is túléli
func _ertesites(szoveg: String, szin: Color, kesleltetes: = 0.0) -> void:
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", _stilus(Color(0.11, 0.07, 0.04, 0.95), szin, 12))
	p.z_index = 100
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: = _cimke(p, szoveg, 20)
	l.add_theme_color_override("font_color", szin)
	add_child(p)
	p.modulate.a = 0.0
	await get_tree().process_frame
	if not is_instance_valid(p):
		return
	p.position = Vector2((size.x - p.size.x) / 2.0, -p.size.y)
	var tw: = p.create_tween()
	tw.tween_interval(kesleltetes)
	tw.tween_callback(func(): Hang.szol("lap", 1.8))
	tw.parallel().tween_property(p, "modulate:a", 1.0, 0.3)
	tw.parallel().tween_property(p, "position:y", 16.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.6)
	tw.tween_callback(p.queue_free)
func _ertek_cimke(s: String) -> Label:
	var l: = Label.new()
	l.text = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l
func _szabaly_menu() -> void:
	var v: = _panel(_uj_kepernyo(), 820)
	_szabaly_tartalom(v)
	_gomb(v, Nyelv.t("vissza"), _fomenu)
func _szabaly_tartalom(v: VBoxContainer) -> void:
	_cimke(v, Nyelv.t("szabaly"), 30)
	var g: = ScrollContainer.new()
	g.custom_minimum_size = Vector2(820, 470)
	g.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(g)
	var doboz: = VBoxContainer.new()
	doboz.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_child(doboz)
	var kepek: = HBoxContainer.new()
	kepek.alignment = BoxContainer.ALIGNMENT_CENTER
	doboz.add_child(kepek)
	for minta in[[0, 2], [1, 1], [2, 3], [3, 1], [4, 1], [5, 1], [6, 1], [7, 0]]:
		var c: = Control.new()
		c.custom_minimum_size = Vector2(72, 72)
		c.draw.connect(func(): Rajz.mezo(c, Rect2(Vector2.ZERO, c.custom_minimum_size), minta))
		kepek.add_child(c)
	var l: = _cimke(doboz, Nyelv.t("szabaly_szoveg"), 19, false)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 800
func _online_menu() -> void:
	var v: = _panel(_uj_kepernyo(), 460)
	_cimke(v, Nyelv.t("online"), 30)
	Fiok.beolvas()
	if not Fiok.belepve():
		var l: = _cimke(v, Nyelv.t("belepes_kell_web" if OS.has_feature("web") else "belepes_kell"), 17)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if OS.has_feature("web"):
			_gomb(v, Nyelv.t("belepes"), func(): JavaScriptBridge.eval("window.open('../../fiok.html', '_blank')", true))
		else:
			# launcher nélkül (pl. telefonon): belépés itt, a Parthenon-fiókkal
			var fn: = LineEdit.new()
			fn.placeholder_text = Nyelv.t("fioknev_email")
			v.add_child(fn)
			var jsz: = LineEdit.new()
			jsz.placeholder_text = Nyelv.t("jelszo")
			jsz.secret = true
			v.add_child(jsz)
			var uz: = _cimke(v, "", 15)
			uz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			var bg: Button
			bg = _gomb(v, Nyelv.t("belep_itt"), func():
				if fn.text.strip_edges() == "" or jsz.text == "":
					return
				bg.disabled = true
				uz.text = "…"
				Fiok.belep(fn.text.strip_edges(), jsz.text, func(hiba: String):
					if hiba == "":
						_online_menu()
					else:
						bg.disabled = false
						uz.text = Nyelv.t("belep_rossz" if hiba == "rossz" else "h_szerver")))
		_gomb(v, Nyelv.t("ujra_nez"), _online_menu)
		_gomb(v, Nyelv.t("vissza"), _fomenu)
		return
	if str(Adat.beall["nev"]).strip_edges() == "" and Fiok.nev != "":
		Adat.beall["nev"] = Fiok.nev.left(16)
		Adat.ment_beall()
	var nev: = LineEdit.new()
	nev.max_length = 16
	nev.text = str(Adat.beall["nev"])
	nev.placeholder_text = Nyelv.t("jatekos")
	_sor(v, Nyelv.t("nev"), nev)
	var ment: = func():
		Adat.beall["nev"] = nev.text.strip_edges()
		Adat.ment_beall()
	_gomb(v, Nyelv.t("szoba_uj"), func():
		ment.call()
		mod = "gazda"
		en = 0
		helyek = [{ "tipus": "ember", "nev": Adat.nev(), "azon": Alairas.azon(), "ikon": posmod(int(Adat.beall["ikon"]), 4),
			"cim": Adat.cim_index() }]
		_latott = { }
		Halo.csatlakozik(Halo.uj_kod())
		_varakozo())
	var kod: = LineEdit.new()
	kod.max_length = 7
	kod.placeholder_text = "ABC234"
	_sor(v, Nyelv.t("kod"), kod)
	_gomb(v, Nyelv.t("szoba_be"), func():
		ment.call()
		if kod.text.strip_edges().length() >= 6:
			_csatlakozas(kod.text))
	_gomb(v, Nyelv.t("vissza"), _fomenu)
func _csatlakozas(kod: String) -> void:
	mod = "vendeg"
	helyek = []
	a = { }
	_gazda_csend = 0.0
	Halo.csatlakozik(kod)
	_varakozo()
func _varakozo() -> void:
	var v: = _panel(_uj_kepernyo(), 420)
	_cimke(v, Nyelv.t("kapcsol"), 26)
	_gomb(v, Nyelv.t("vissza"), _fomenu)
func _ikon_valaszt(k: int) -> void:
	Adat.beall["ikon"] = k
	Adat.ment_beall()
	if mod == "gazda":
		if _szabad_ikon(k, 0) == k:
			helyek[0]["ikon"] = k
			_lobbi_kuld()
			_lobbi()
	elif mod == "vendeg":
		Halo.kuld(Alairas.alair(Halo.kod, { "t": "ikon", "ikon": k }))
func _lobbi() -> void:
	Rajz.allat = _menu_allat() if mod == "gazda" else _lobbi_allat
	var v: = _panel(_uj_kepernyo(), 860)
	_cimke(v, Nyelv.t("kod_kuld" if mod == "gazda" else "varunk"), 18)
	_cimke(v, Halo.kod.substr(0, 3) + "-" + Halo.kod.substr(3), 46).add_theme_color_override("font_color", Color("ffcf5a"))
	if mod == "gazda":
		_gomb(v, Nyelv.t("masol"), func(): DisplayServer.clipboard_set(Halo.kod))
	var sajat: = 0 if mod == "gazda" else en
	var ikonsor: = HBoxContainer.new()
	ikonsor.alignment = BoxContainer.ALIGNMENT_CENTER
	ikonsor.add_theme_constant_override("separation", 12)
	v.add_child(ikonsor)
	_cimke(ikonsor, Nyelv.t("ikonod"), 18, false)
	for k in 4:
		var foglalt: = false
		var enyem: = false
		for hi in helyek.size():
			if int(helyek[hi].get("ikon", -1)) == k:
				if hi == sajat:
					enyem = true
				else:
					foglalt = true
		var b: = TextureButton.new()
		b.texture_normal = Rajz.kep(Rajz.KEPNEV[k])
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		b.custom_minimum_size = Vector2(60, 60)
		b.disabled = foglalt
		b.modulate = Color(1, 1, 1) if enyem else (Color(0.3, 0.3, 0.3, 0.7) if foglalt else Color(0.7, 0.7, 0.7))
		b.tooltip_text = Nyelv.t(EROKULCS[k])
		b.pressed.connect(_ikon_valaszt.bind(k))
		if enyem:
			var keret: = PanelContainer.new()
			keret.add_theme_stylebox_override("panel", _stilus(Color(1, 0.85, 0.35, 0.25), Color("ffd98a"), 12))
			keret.add_child(b)
			ikonsor.add_child(keret)
		else:
			ikonsor.add_child(b)
	var racs: = GridContainer.new()
	racs.columns = 2
	v.add_child(racs)
	for i in Szabaly.MAX_JATEKOS:
		var s: String = Nyelv.t("ures")
		var cella: = HBoxContainer.new()
		cella.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		racs.add_child(cella)
		if i < helyek.size():
			s = str(helyek[i]["nev"]) + ("  (%s)" % Nyelv.t("gep") if helyek[i]["tipus"] == "gep" else "")
			var ik: = TextureRect.new()
			ik.texture = Rajz.kep(Rajz.KEPNEV[posmod(int(helyek[i].get("ikon", i)), 4)])
			ik.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ik.custom_minimum_size = Vector2(28, 28)
			var cim: = Adat.cim_ervenyes(helyek[i].get("cim", -1))
			if cim >= 0:
				# megszerzett cím: a figura a cím színű keretben, a név mellett a cím
				var keret: = PanelContainer.new()
				var st: = _stilus(Color(Adat.CIMEK[cim]["szin"], 0.18), Adat.CIMEK[cim]["szin"], 8)
				st.set_content_margin_all(2)
				keret.add_theme_stylebox_override("panel", st)
				keret.add_child(ik)
				cella.add_child(keret)
			else:
				cella.add_child(ik)
			_cimke(cella, "%d.  %s" % [i + 1, s], 18, false)
			if cim >= 0:
				_cimke(cella, "– " + Nyelv.t(Adat.CIMEK[cim]["kulcs"]), 15, false).add_theme_color_override("font_color", Adat.CIMEK[cim]["szin"])
		else:
			_cimke(cella, "%d.  %s" % [i + 1, s], 18, false)
	if mod == "gazda":
		var h: = HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(h)
		_gomb(h, Nyelv.t("gep_be"), func():
			if helyek.size() < Szabaly.MAX_JATEKOS:
				helyek.append({ "tipus": "gep", "nev": ["Kotkoda", "Tarajos", "Pipi néni"][helyek.size() - 1], "azon": "", "ikon": _szabad_ikon(0) })
				_lobbi_kuld()
				_lobbi())
		_gomb(h, Nyelv.t("gep_ki"), func():
			for i in range(helyek.size() - 1, 0, -1):
				if helyek[i]["tipus"] == "gep":
					helyek.remove_at(i)
					break
			_lobbi_kuld()
			_lobbi())
		var szab: = _jatekszabaly_mezok(v)
		# állatváltás: mentés, a vendégek is megkapják, és a várószoba az új figurákkal rajzolódik újra
		szab["allat"].item_selected.connect(func(_idx: int):
			szab["ment"].call()
			_lobbi_kuld()
			_lobbi.call_deferred())
		var indit: = _gomb(v, Nyelv.t("indit"), func():
			szab["ment"].call()
			_indit_uj())
		indit.disabled = helyek.size() < 2
	_gomb(v, Nyelv.t("vissza"), _fomenu)
func _lobbi_kuld() -> void:
	var lista: = helyek.map(func(h): return { "nev": h["nev"], "tipus": h["tipus"], "azon": h["azon"], "ikon": int(h.get("ikon", 0)),
		"cim": int(h.get("cim", -1)) })
	Halo.kuld({ "t": "lobbi", "helyek": lista, "allat": _menu_allat() })
func _halo_allapot(s: String) -> void:
	if s == "kesz":
		if mod == "gazda":
			if jatek_fut:
				_allapot_kuld({ })
			else:
				_lobbi()
		elif mod == "vendeg":
			Halo.kuld(_be_uzenet())
			_sziv_t = 0.0
	else:
		_fomenu(Nyelv.t("h_bontva" if s == "bontva" else "h_szerver"))
## Belépő/életjel üzenet a vendégtől: a nyilvános kulcsával és aláírva (lásd Alairas)
func _be_uzenet() -> Dictionary:
	return Alairas.alair(Halo.kod, { "t": "be", "nev": Adat.nev(), "v": Halo.PROTOKOLL, "ikon": int(Adat.beall["ikon"]),
		"cim": Adat.cim_index(), "kulcs": Alairas.nyilvanos() })
func _hely_azon(azon: String) -> int:
	for i in helyek.size():
		if azon != "" and str(helyek[i]["azon"]) == azon:
			return i
	return -1
func _halo_uzenet(m: Dictionary) -> void:
	var t: = str(m.get("t", ""))
	var azon: = str(m.get("azon", ""))
	if t == "dob":
		# kiesett játékos dobása: csak látvány, a gazdának sem kell vele mit kezdenie
		if jatek_fut:
			_dobas_mozdulat(int(m.get("h", -1)), int(m.get("c", -1)))
		return
	if mod == "gazda":
		var i: = _hely_azon(azon)
		# a vendégek üzenetei csak akkor számítanak, ha a hely gazdájának kulcsával vannak aláírva
		# (az azonosító nyilvános, azzal más nem léphet helyette)
		var hiteles: = false
		if i >= 0 and t in Alairas.MEZOK:
			hiteles = Alairas.ellenoriz(Halo.kod, helyek[i], m)
		if hiteles:
			_latott[azon] = 0.0
			if helyek[i]["tipus"] == "kiesett":
				helyek[i]["tipus"] = "tavoli"
		match t:
			"be":
				if int(m.get("v", 0)) != Halo.PROTOKOLL:
					Halo.kuld({ "t": "nem", "azon": azon, "ok": "h_verzio" })
				elif i >= 0:
					if hiteles:
						if jatek_fut:
							_allapot_kuld({ })
						else:
							_lobbi_kuld()
				elif not jatek_fut and helyek.size() < Szabaly.MAX_JATEKOS:
					var kulcs: = str(m.get("kulcs", ""))
					var uj_hely: = { "tipus": "tavoli", "nev": "", "azon": azon, "kulcs": kulcs, "n": 0,
						"ikon": _szabad_ikon(posmod(int(m.get("ikon", 0)), 4)), "cim": Adat.cim_ervenyes(m.get("cim", -1)) }
					# új vendég: a kulcs az azonosítóhoz tartozik, és az üzenetet azzal írták alá
					if Alairas.kulcs_jo(azon, kulcs) and Alairas.ellenoriz(Halo.kod, uj_hely, m):
						var n: = str(m.get("nev", "")).strip_edges().left(16)
						uj_hely["nev"] = n if n != "" else Nyelv.t("jatekos")
						helyek.append(uj_hely)
						_latott[azon] = 0.0
						Hang.csirke()
						_lobbi_kuld()
						_lobbi()
				elif azon != "":
					Halo.kuld({ "t": "nem", "azon": azon, "ok": "h_tele" })
			"ikon":
				var k: = posmod(int(m.get("ikon", 0)), 4)
				if hiteles and not jatek_fut and _szabad_ikon(k, i) == k:
					helyek[i]["ikon"] = k
					_lobbi_kuld()
					_lobbi()
			"lep":
				if hiteles and jatek_fut and i == int(a["soron"]):
					if str(m.get("act", "")) == "huz":
						_huz(int(m.get("h", -1)))
					elif str(m.get("act", "")) == "forg":
						_forg = posmod(int(m.get("f", 0)), 4)
						Halo.kuld({ "t": "forg", "f": _forg, "i": i })
						_tartott_forgat()
					else:
						_lerak(Vector2i(int(m.get("x", 0)), int(m.get("y", 0))), int(m.get("f", 0)))
	elif mod == "vendeg":
		if t in["lobbi", "all", "el_g"]:
			_gazda_csend = 0.0
		match t:
			"nem":
				if azon == Alairas.azon():
					_fomenu(Nyelv.t(str(m.get("ok", "h_tele"))))
			"lobbi":
				if not jatek_fut:
					var al: = str(m.get("allat", "csirke"))
					_lobbi_allat = al if Rajz.allat_kesz(al) else "csirke"
					helyek = m.get("helyek", [])
					en = _hely_azon(Alairas.azon())
					if en >= 0:
						_lobbi()
			"all":
				var uj_helyek: Array = m.get("helyek", [])
				helyek = uj_helyek
				var i: = _hely_azon(Alairas.azon())
				if i < 0 or not m.get("a") is Dictionary:
					return
				en = i
				var uj_jatek: = not jatek_fut or (bool(a.get("vege", false)) and not bool(m["a"].get("vege", false)))
				var lepes_elott: = int(a.get("lepes", -1))
				a = m["a"]
				_korido = int(m.get("korido", 0))
				if uj_jatek:
					_asztal()
					if int(a["lepes"]) == 0:
						_kocka_ablak()
				if int(a["lepes"]) != lepes_elott and not uj_jatek:
					_forg = 0
					_mozdulat(m.get("e", { }))
				else:
					_frissit()
			"forg":
				if jatek_fut and int(m.get("i", -1)) != en:
					_forg = int(m.get("f", 0))
					_tartott_forgat()
func _allapot_kuld(esemeny: Dictionary) -> void:
	var masolat: = a.duplicate()
	var rejtett: Array = []
	rejtett.resize(a["pakli"].size())
	rejtett.fill(0)
	masolat["pakli"] = rejtett
	var lista: = helyek.map(func(h): return { "nev": h["nev"], "tipus": h["tipus"], "azon": h["azon"], "ikon": int(h.get("ikon", 0)),
		"cim": int(h.get("cim", -1)) })
	Halo.kuld({ "t": "all", "a": masolat, "helyek": lista, "e": esemeny, "korido": _korido })
func _indit_uj() -> void:
	var jk: Array = []
	for i in helyek.size():
		jk.append({ "nev": helyek[i]["nev"], "gep": helyek[i]["tipus"] == "gep", "ikon": int(helyek[i].get("ikon", i % 4)) })
	a = Szabaly.uj(jk, int(Adat.beall["elet"]), int(Adat.beall["toltes"]), randi(), int(Adat.beall["kezdes"]))
	a["segit"] = bool(Adat.beall["segit"])
	a["allat"] = str(Adat.beall["allat"]) if Rajz.allat_kesz(str(Adat.beall["allat"])) else "csirke"
	# minden meccs másik kocsmában (a vendégek is ezt látják, mert az állapottal megy)
	var k: = randi_range(0, Hatter.KOCSMAK.size() - 1)
	if Hatter.KOCSMAK.size() > 1 and k == _utolso_kocsma:
		k = (k + randi_range(1, Hatter.KOCSMAK.size() - 1)) % Hatter.KOCSMAK.size()
	_utolso_kocsma = k
	a["kocsma"] = k
	_korido = int(Adat.beall["korido"])
	en = 0
	for i in helyek.size():
		if helyek[i]["tipus"] == "ember":
			en = i
			break
	_asztal()
	_valtozott({ })
	Hang.szol("kukorek")
	_kocka_ablak()


# A játszma eleje: ki kezd. Kockadobásnál pörgő kockákkal megmutatjuk mindenki dobását.
func _kocka_ablak() -> void:
	var dob: Array = a.get("dobasok", [])
	var kezdo: = int(a.get("kezdo", a["soron"]))
	var kezd_szoveg: = Nyelv.t("kezd", [a["jatekosok"][kezdo]["nev"]])
	_naplo.append(kezd_szoveg)
	var volt_dobas: = false
	for d in dob:
		if not d.is_empty():
			volt_dobas = true
	if not volt_dobas:
		_frissit()
		return
	var v: = _fedo_nyit()
	var ez_a_fedo: = _fedo
	_anim = 6.0
	_cimke(v, Nyelv.t("kocka_cim"), 24)
	var sorok: Array = []
	for i in dob.size():
		if dob[i].is_empty():
			continue
		var h: = HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 10)
		v.add_child(h)
		var nev: = _cimke(h, str(a["jatekosok"][i]["nev"]), 20, false)
		nev.custom_minimum_size.x = 170
		nev.clip_text = true
		var k1: = Kocka.new(44)
		var k2: = Kocka.new(44)
		h.add_child(k1)
		h.add_child(k2)
		var osszeg: = _cimke(h, "", 20, false)
		osszeg.custom_minimum_size.x = 190
		sorok.append([k1, k2, osszeg, dob[i]])
	var eredmeny: = _cimke(v, "", 26)
	eredmeny.add_theme_color_override("font_color", Color("ffcf5a"))
	var porget: = func(_x: float) -> void:
		for s in sorok:
			s[0].ertek = randi_range(1, 6)
			s[1].ertek = randi_range(1, 6)
	var tw: = create_tween()
	tw.tween_method(porget, 0.0, 1.0, 1.3)
	tw.tween_callback(func():
		Hang.szol("lap", 0.9)
		for s in sorok:
			var utolso: Array = s[3].back()
			s[0].ertek = int(utolso[0])
			s[1].ertek = int(utolso[1])
			s[2].text = "= %d" % (int(utolso[0]) + int(utolso[1]))
			if s[3].size() > 1:
				s[2].text += "  (%s)" % Nyelv.t("ujradobas")
		eredmeny.text = kezd_szoveg
		Hang.csirke())
	var zar: = func():
		if _fedo == ez_a_fedo:
			_anim = 0.0
			_fedo_zar()
			_frissit()
	_gomb(v, Nyelv.t("kezdjuk"), zar)
	get_tree().create_timer(6.0).timeout.connect(zar)
func _folytat() -> void:
	var m: = Adat.mentett_jatek()
	if m.is_empty():
		return
	a = m["allapot"]
	helyek = m["helyek"]
	en = int(m.get("en", 0))
	_korido = int(m.get("korido", 0))
	mod = "gazda" if m.get("online", false) else "helyi"
	_asztal()
	if mod == "gazda":
		_latott = { }
		for h in helyek:
			if h["tipus"] in["tavoli", "kiesett"]:
				h["tipus"] = "tavoli"
				_latott[h["azon"]] = 0.0
		Halo.csatlakozik(str(m.get("kod", Halo.uj_kod())))
	_frissit()
func _ment() -> void:
	if mod == "vendeg" or a.is_empty():
		return
	if a["vege"]:
		Adat.torol_mentes()
		return
	Adat.ment_jatek({ "allapot": a, "helyek": helyek, "en": en, "korido": _korido,
		"online": mod == "gazda", "kod": Halo.kod })
func _asztal() -> void:
	Rajz.allat = str(a.get("allat", "csirke"))
	_halal_latva = false
	jatek_fut = true
	szunet = false
	_stat_kesz = false
	_forg = 0
	_naplo = []
	_kor_jel = Vector2i(-1, -1)
	_fejlec_jel = Vector2i(-1, -1)
	_idozito_jel = -1
	var lap: = _uj_kepernyo()
	var alap: = Control.new()
	alap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lap.add_child(alap)
	_alap = alap
	_tartott = null
	_anim = 0.0
	_gep_terv = { }
	alap.set_anchors_preset(Control.PRESET_CENTER)
	alap.offset_left = -640
	alap.offset_top = -360
	alap.offset_right = 640
	alap.offset_bottom = 360
	# bal felső sarok: menügomb, mellette a kör és az idő
	_fejlec = _cimke(alap, "", 17, false)
	_fejlec.position = Vector2(96, 2)
	_idozito = _cimke(alap, "", 15, false)
	_idozito.position = Vector2(96, 23)
	var menu: = _gomb(alap, Nyelv.t("menu"), _szunet_menu)
	menu.position = Vector2(4, 4)
	menu.size = Vector2(84, 34)
	_ellenfelek = { }
	var masok: Array = []
	for k in range(1, helyek.size()):
		masok.append(k)
	var ulesek: Array = [[Vector2(4, 180)], [Vector2(4, 180), Vector2(986, 366)],
		[Vector2(4, 48), Vector2(4, 384), Vector2(986, 366)]][clampi(masok.size(), 1, 3) - 1]
	for idx in masok.size():
		var p: = PanelContainer.new()
		p.position = ulesek[idx]
		p.custom_minimum_size = Vector2(290, 332)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		alap.add_child(p)
		var v: = VBoxContainer.new()
		p.add_child(v)
		var fej: = HBoxContainer.new()
		v.add_child(fej)
		var portre: = Portre.new(56)
		fej.add_child(portre)
		var info: = _info(fej, 14)
		info.custom_minimum_size.x = 226
		var sav: = _sav(v)
		var t: = Tabla.new()
		t.custom_minimum_size = Vector2(286, 220)
		t.max_mezo = 52
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(t)
		_ellenfelek[masok[idx]] = { "panel": p, "info": info, "sav": sav, "tabla": t, "portre": portre }
	_kinalat = []
	for i in 3:
		var g: = LapGomb.new(KIN_M)
		g.position = Vector2(KIN_X + i * KIN_D, KIN_Y)
		g.kattintas.connect(_huz_kattintas.bind(i))
		alap.add_child(g)
		_kinalat.append(g)
		var c: = _cimke(alap, Nyelv.t("ingyen") if i == 0 else Nyelv.t("arany_ar", [i]), 16)
		c.position = Vector2(KIN_X + i * KIN_D - 8, KIN_Y + KIN_M + 6)
		c.size = Vector2(KIN_M + 16, 22)
	_pakli_gomb = LapGomb.new(KIN_M)
	_pakli_gomb.position = Vector2(PAKLI_X, KIN_Y)
	_pakli_gomb.kattintas.connect(_huz_kattintas.bind(-1))
	alap.add_child(_pakli_gomb)
	_pakli_cimke = _cimke(alap, "", 16)
	_pakli_cimke.position = Vector2(PAKLI_X - 14, KIN_Y + KIN_M + 6)
	_pakli_cimke.size = Vector2(KIN_M + 28, 22)
	_uzenet = _cimke(alap, "", 18)
	_uzenet.clip_text = true
	_uzenet.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_uzenet.position = Vector2(298, 154)
	_uzenet.size = Vector2(684, 26)
	_sajat_tabla = Tabla.new()
	_sajat_tabla.position = Vector2(300, 184)
	_sajat_tabla.size = Vector2(680, 456)
	_sajat_tabla.max_mezo = 92
	_sajat_tabla.erintos = _erintos
	_sajat_tabla.lerakas.connect(_lerak_kattintas)
	_sajat_tabla.forgatas.connect(_forgat)
	_sajat_tabla.szellem_valtozott.connect(_sajat_frissit)
	alap.add_child(_sajat_tabla)
	var sf: = HBoxContainer.new()
	sf.position = Vector2(298, 644)
	sf.size = Vector2(684, 74)
	sf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alap.add_child(sf)
	_sajat_portre = Portre.new(62)
	sf.add_child(_sajat_portre)
	_sajat_info = _info(sf, 15)
	_sajat_info.custom_minimum_size.x = 300
	_sajat_sav = _sav(sf)
	_kez = LapGomb.new(KEZ_M)
	_kez.position = KEZ_HELY - Vector2(KEZ_M, KEZ_M) / 2.0
	_kez.kattintas.connect(_forgat)
	alap.add_child(_kez)
	var jv: = VBoxContainer.new()
	jv.position = Vector2(992, 236)
	jv.size = Vector2(280, 124)
	jv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alap.add_child(jv)
	_forgat_gomb = _gomb(jv, Nyelv.t("forgat"), _forgat)
	_naplo_cimke = _cimke(jv, "", 13, false)
	_naplo_cimke.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_naplo_cimke.custom_minimum_size = Vector2(280, 74)
	_naplo_cimke.clip_text = true
func _info(szulo: Node, meret: int) -> RichTextLabel:
	var r: = RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size.x = 264
	r.add_theme_font_size_override("normal_font_size", meret)
	r.add_theme_font_size_override("bold_font_size", meret + 2)
	r.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.01))
	r.add_theme_constant_override("outline_size", 6)
	szulo.add_child(r)
	return r
func _sav(szulo: Node) -> CombSav:
	var p: = CombSav.new()
	p.custom_minimum_size.x = 290
	szulo.add_child(p)
	return p
func _nezo() -> int:
	if mod == "helyi" and _anim <= 0.0 and helyek[int(a["soron"])]["tipus"] == "ember":
		en = int(a["soron"]) if _emberek() > 1 else en
	return en
func _emberek() -> int:
	return helyek.filter(func(h): return h["tipus"] == "ember").size()
func _en_jovok() -> bool:
	return jatek_fut and not a["vege"] and int(a["soron"]) == en and helyek[en]["tipus"] in["ember", "tavoli"]
func _kez_lap() -> Array:
	if int(a["kezben"]) < 0:
		return[]
	return Szabaly.forgat(Szabaly.pakli()[int(a["kezben"])], _forg)
const SZINKOD: = ["ff6b5e", "6fa8ff", "ffd34d", "6fd97a"]
const EROKULCS: = ["tamad", "varazs", "pajzs", "vedo"]
func _ero_szoveg(tabla: Dictionary, uj_tabla: Dictionary, egy_sor: bool) -> String:
	var e: = Szabaly.ero(tabla)
	var u: = Szabaly.ero(uj_tabla)
	var reszek: Array = []
	for f in 4:
		var s: = "[color=#%s]%s [b]%d[/b][/color]" % [SZINKOD[f], Nyelv.t(EROKULCS[f]), e[f]]
		if u[f] != e[f]:
			s += " » [b]%d[/b]" % u[f]
		reszek.append(s)
	if egy_sor:
		return "%s  %s\n%s  %s" % reszek
	return "\n".join(reszek)
func _frissit() -> void:
	if not jatek_fut:
		return
	var n: = _nezo()
	if n != en:
		en = n
	var masok: Array = []
	for k in range(1, helyek.size()):
		masok.append((en + k) % helyek.size())
	var panelek: Array = _ellenfelek.values()
	var uj: = { }
	for i in masok.size():
		uj[masok[i]] = panelek[i]
	_ellenfelek = uj
	var soron: = int(a["soron"])
	for i in _ellenfelek:
		var j: Dictionary = a["jatekosok"][i]
		var e: Dictionary = _ellenfelek[i]
		var jel: = "» " if i == soron else ""
		var nev: = _sorszam(i) + str(j["nev"]) + (" (%s)" % Nyelv.t("gep") if helyek[i]["tipus"] in["gep", "kiesett"] else "")
		e["info"].text = "[b]%s%s[/b]   %s\n%s" % [jel, nev.replace("[", "("), Nyelv.t("arany", [int(j["arany"])]), _ero_szoveg(j["tabla"], j["tabla"], true)]
		_sav_beallit(e["sav"], int(j["elet"]))
		e["tabla"].segit = bool(a.get("segit", true))
		e["tabla"].material = Rajz.szurke() if int(j["elet"]) <= 0 else null
		e["tabla"].beallit(j["tabla"], [])
		e["portre"].hely = int(j.get("ikon", i))
		e["portre"].soron = i == soron and not a["vege"]
		e["portre"].queue_redraw()
		e["panel"].modulate = Color(1, 1, 1, 1.0 if int(j["elet"]) > 0 else 0.4)
	var en_j: Dictionary = a["jatekosok"][en]
	_hatter.kocsma = int(a.get("kocsma", 0))
	_sajat_portre.hely = int(en_j.get("ikon", en))
	_sajat_tabla.segit = bool(a.get("segit", true))
	_sajat_tabla.material = Rajz.szurke() if int(en_j["elet"]) <= 0 else null
	if int(en_j["elet"]) <= 0 and _anim <= 0.0 and helyek[en]["tipus"] in ["ember", "tavoli"]:
		_halal()
	_sajat_portre.soron = en == soron and not a["vege"]
	_sajat_portre.queue_redraw()
	_sajat_tabla.beallit(en_j["tabla"], _kez_lap() if _en_jovok() else[])
	var most_jovok: = _en_jovok()
	if most_jovok and not _jottem and int(a["kezben"]) < 0:
		Hang.szol("csengo")
	_jottem = most_jovok
	_sajat_frissit()
	_sav_beallit(_sajat_sav, int(en_j["elet"]))
	for i in 3:
		var g: = _kinalat[i]
		g.visible = i < a["kinalat"].size()
		if g.visible:
			g.mezok = Szabaly.pakli()[int(a["kinalat"][i])]
			g.aktiv = _en_jovok() and Szabaly.huzhato(a, i)
			g.modulate = Color(1, 1, 1) if not _en_jovok() or g.aktiv or int(a["kezben"]) >= 0 else Color(0.55, 0.55, 0.55)
			g.queue_redraw()
	_pakli_gomb.aktiv = _en_jovok() and Szabaly.huzhato(a, -1)
	_pakli_gomb.visible = not a["pakli"].is_empty()
	_pakli_gomb.queue_redraw()
	_pakli_cimke.text = "%s: %d" % [Nyelv.t("pakli"), a["pakli"].size()]
	_kez.visible = int(a["kezben"]) >= 0
	if _kez.visible:
		_kez.mezok = _kez_lap()
		_kez.aktiv = _en_jovok()
		_kez.queue_redraw()
	_forgat_gomb.visible = _kez.visible and _en_jovok()
	if a["vege"]:
		_uzenet.text = ""
	elif _kiestem():
		_uzenet.text = Nyelv.t("dobalj")
	elif not _en_jovok():
		_uzenet.text = Nyelv.t("o_jon", [a["jatekosok"][soron]["nev"]])
	elif int(a["kezben"]) >= 0:
		_uzenet.text = Nyelv.t("rakd")
	elif mod == "helyi" and _emberek() > 1:
		_uzenet.text = Nyelv.t("x_valaszt", [en_j["nev"]])
	else:
		_uzenet.text = Nyelv.t("te_jossz")
	_naplo_cimke.text = "\n".join(_naplo.slice(-3))
	_fejlec_frissit()
	if a["vege"] and _fedo == null and _anim <= 0.0:
		_vege_kepernyo()
func _fejlec_frissit() -> void:
	var jel: = Vector2i(int(a["kor"]), int(a["ido"]))
	if jel == _fejlec_jel:
		return
	_fejlec_jel = jel
	_fejlec.text = "%s   •   %s" % [Nyelv.t("kor", [jel.x]), Nyelv.t("ido", [_ido_szoveg(jel.y)])]
## Kiestem-e (és nem gép játszik helyettem)
func _kiestem() -> bool:
	return int(a["jatekosok"][en]["elet"]) <= 0 and helyek[en]["tipus"] in ["ember", "tavoli"]
## Kiesett játékos: kattintás egy élő ellenfél paneljére – megdobja (csak látvány, a játékra nincs hatása)
func _input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	if not jatek_fut or a.is_empty() or a["vege"] or _fedo != null or not _kiestem():
		return
	if Time.get_ticks_msec() < _dobas_kesz:
		return
	var hol: = get_global_mouse_position()
	for i in _ellenfelek:
		var p: PanelContainer = _ellenfelek[i]["panel"]
		if p.visible and p.get_global_rect().has_point(hol) and int(a["jatekosok"][i]["elet"]) > 0:
			_dobas_kesz = Time.get_ticks_msec() + DOBAS_SZUNET
			_dobas_mozdulat(en, i)
			if Halo.bent:
				Halo.kuld({ "t": "dob", "h": en, "c": i })
			return
func _dobas_mozdulat(h: int, c: int) -> void:
	var db: int = a["jatekosok"].size()
	if not jatek_fut or h < 0 or c < 0 or h >= db or c >= db or h == c:
		return
	var honnan_t: = _tabla_of(h)
	var cel_t: = _tabla_of(c)
	var honnan: = _asztal_pont(honnan_t, honnan_t.size / 2.0)
	var cel: = _asztal_pont(cel_t, cel_t.size / 2.0) + Vector2(randf_range(-50, 50), randf_range(-35, 35))
	var targy: = Rajz.dobnivalo()
	# ha engem dobnak meg, nagy; ha két másik játékos között repül, kicsi marad
	var nagy: = c == en
	var d: = _uj_repulo(honnan, 84.0 if nagy else 46.0)
	d.targy = targy
	d.z_index = 25
	Hang.szol("lap", 0.6)
	var tw: = d.repul(cel, 0.6, -1.0, 150.0, randf_range(2.0, 3.0) * TAU * (1.0 if randf() < 0.5 else -1.0))
	tw.tween_callback(func():
		d.queue_free()
		var l: = _uj_repulo(cel, 170.0 if nagy else 96.0)
		l.targy = targy
		l.loccs = true
		l.z_index = 25
		l.rotation = randf() * TAU
		l.scale = Vector2.ONE * 0.35
		var tw2: = l.create_tween()
		tw2.tween_property(l, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw2.tween_interval(0.7)
		tw2.tween_property(l, "modulate:a", 0.0, 0.6)
		tw2.tween_callback(l.queue_free)
		if targy == "tojas":
			Hang.csirke(0.12)
		Hang.szol("utes", 1.7))
## Hányadik a körben (a kezdőtől számolva): „2. Név”
func _sorszam(i: int) -> String:
	var db: int = a["jatekosok"].size()
	return "%d. " % (posmod(i - int(a.get("kezdo", 0)), db) + 1)
func _sajat_frissit() -> void:
	var j: Dictionary = a["jatekosok"][en]
	var uj: Dictionary = j["tabla"]
	var segit: = bool(a.get("segit", true))
	if _sajat_tabla.szellem != null and not _sajat_tabla.kezben.is_empty() and Szabaly.lerakhato(j["tabla"], _sajat_tabla.szellem):
		uj = Szabaly.ratesz(j["tabla"], _sajat_tabla.kezben, _sajat_tabla.szellem)
		var reszek: Array = []
		var tam: = Szabaly.ero(uj)
		for i in a["jatekosok"].size():
			var o: Dictionary = a["jatekosok"][i]
			if i != en and int(o["elet"]) > 0:
				reszek.append("%s −%d" % [o["nev"], Szabaly.sebzes(tam, Szabaly.ero(o["tabla"]))])
		_uzenet.text = Nyelv.t("elonezet", [",  ".join(reszek)]) if segit else Nyelv.t("rakd")
		if _erintos:
			_uzenet.text += "  •  " + Nyelv.t("megegy")
	elif _en_jovok() and int(a["kezben"]) >= 0:
		_uzenet.text = Nyelv.t("rakd")
	var jel: = "» " if int(a["soron"]) == en else ""
	_sajat_info.text = "[b]%s%s[/b]   %s\n%s" % [jel, (_sorszam(en) + str(j["nev"])).replace("[", "("), Nyelv.t("arany", [int(j["arany"])]), _ero_szoveg(j["tabla"], uj if segit else j["tabla"], true)]
## Kiestem: középen nagyban a halott figura, az asztalom elszürkül (azt a _frissit intézi)
func _halal() -> void:
	if _halal_latva or not jatek_fut:
		return
	_halal_latva = true
	var h: = Halott.new(int(a["jatekosok"][en].get("ikon", en)))
	_alap.add_child(h)
	h.position = Vector2(640, 380) - h.size / 2.0
	h.scale = Vector2.ONE * 0.2
	Hang.szol("utes", 0.7)
	Hang.szol("kukorek", 0.55, 0.25)
	var tw: = h.create_tween()
	tw.tween_property(h, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.0)
	tw.tween_property(h, "modulate:a", 0.0, 0.8)
	tw.tween_callback(h.queue_free)
func _sav_beallit(p: CombSav, elet: int) -> void:
	p.max_value = float(a["max_elet"])
	if _anim <= 0.0 or not p.has_meta("volt"):
		p.value = elet
		p.set_meta("volt", true)
	elif int(p.value) != elet and p.get_meta("cel", -1) != elet:
		p.set_meta("cel", elet)
		p.create_tween().tween_property(p, "value", float(elet), 0.6).set_delay(1.15)
func _forgat() -> void:
	if not jatek_fut or int(a.get("kezben", -1)) < 0 or not _en_jovok() or szunet:
		return
	_forg = (_forg + 1) % 4
	Hang.szol("lap", 1.6)
	_frissit()
	_kez.pivot_offset = _kez.size / 2.0
	_kez.rotation = - PI / 2.0
	_kez.create_tween().tween_property(_kez, "rotation", 0.0, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if mod == "gazda":
		Halo.kuld({ "t": "forg", "f": _forg, "i": en })
	elif mod == "vendeg":
		Halo.kuld(Alairas.alair(Halo.kod, { "t": "lep", "act": "forg", "f": _forg }))
func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or not jatek_fut:
		return
	if e.keycode == KEY_R or e.keycode == KEY_SPACE:
		_forgat()
	elif e.keycode == KEY_ESCAPE:
		if szunet:
			_fedo_zar()
		else:
			_szunet_menu()
func _huz_kattintas(honnan: int) -> void:
	if not _en_jovok() or szunet:
		return
	if mod == "vendeg":
		Halo.kuld(Alairas.alair(Halo.kod, { "t": "lep", "act": "huz", "h": honnan }))
	else:
		_huz(honnan)
func _lerak_kattintas(p: Vector2i) -> void:
	if not _en_jovok() or szunet:
		return
	if mod == "vendeg":
		Halo.kuld(Alairas.alair(Halo.kod, { "t": "lep", "act": "rak", "x": p.x, "y": p.y, "f": _forg }))
	else:
		_lerak(p, _forg)
func _huz(honnan: int) -> void:
	var ki: = int(a["soron"])
	if Szabaly.huz(a, honnan):
		_forg = 0
		_gep_terv = { }
		_gep_var = randf_range(0.9, 1.5)
		_valtozott({ "huzas": true, "ki": ki, "honnan": honnan, "lap": int(a["kezben"]) })
func _lerak(p: Vector2i, forg: int) -> void:
	var ki: = int(a["soron"])
	var lap_i: = int(a["kezben"])
	var regi: Dictionary = a["jatekosok"][ki]["tabla"].duplicate()
	var e: = Szabaly.lerak(a, p, forg)
	if e.is_empty():
		return
	e["mezok"] = Szabaly.forgat(Szabaly.pakli()[lap_i], forg)
	e["x"] = p.x
	e["y"] = p.y
	e["regi"] = regi
	_gep_var = randf_range(0.7, 1.3)
	_forg = 0
	_sajat_tabla.szellem = null
	_valtozott(e)
func _valtozott(e: Dictionary) -> void:
	_ment()
	if mod == "gazda":
		_allapot_kuld(e)
	_gep_t = 0.0
	_mozdulat(e)
func _sajat_e(i: int) -> bool:
	return i == en or not _ellenfelek.has(i)
func _kez_pont(i: int) -> Vector2:
	if _sajat_e(i):
		return KEZ_HELY
	var p: PanelContainer = _ellenfelek[i]["panel"]
	return p.position + Vector2(145, 200)
func _tabla_of(i: int) -> Tabla:
	return _sajat_tabla if _sajat_e(i) else _ellenfelek[i]["tabla"]
func _asztal_pont(t: Tabla, v: Vector2) -> Vector2:
	return _alap.get_global_transform().affine_inverse() * (t.get_global_transform() * v)
func _uj_repulo(hol: Vector2, meret: float, mezok: Array = []) -> Repulo:
	var r: = Repulo.new(meret, mezok)
	_alap.add_child(r)
	r.position = hol - r.size / 2.0
	return r
func _tartott_el() -> void:
	if is_instance_valid(_tartott):
		_tartott.queue_free()
	_tartott = null
func _tartott_forgat() -> void:
	if is_instance_valid(_tartott) and int(a["kezben"]) >= 0:
		_tartott.fordit(_kez_lap())
		Hang.szol("lap", 1.6)
	_frissit()
func _mozdulat(e: Dictionary) -> void:
	if not jatek_fut:
		return
	if e.has("huzas"):
		_huzas_mozdulat(e)
	elif e.has("mezok"):
		_lerakas_mozdulat(e)
	else:
		_frissit()
func _huzas_mozdulat(e: Dictionary) -> void:
	_anim = 0.65
	_frissit()
	_tartott_el()
	var ki: = int(e["ki"])
	var honnan: = int(e["honnan"])
	var kozepe: = Vector2(KIN_M, KIN_M) / 2.0
	var pakli_hely: = Vector2(PAKLI_X, KIN_Y) + kozepe
	var hol: = pakli_hely if honnan < 0 else Vector2(KIN_X + honnan * KIN_D, KIN_Y) + kozepe
	var r: = _uj_repulo(hol, KIN_M, [] if honnan < 0 else Szabaly.pakli()[int(e["lap"])])
	Hang.szol("lap")
	var tw: = r.repul(_kez_pont(ki), 0.6, KEZ_M if _sajat_e(ki) else 100.0, 80.0)
	if honnan < 0:
		get_tree().create_timer(0.3).timeout.connect(func():
			if is_instance_valid(r):
				r.mezok = Szabaly.pakli()[int(e["lap"])]
				r.queue_redraw())
	else:
		for i in range(honnan, 3):
			var g: = _kinalat[i]
			var veg: = Vector2(KIN_X + i * KIN_D, KIN_Y)
			if i == 2:
				if g.visible:
					g.modulate.a = 0.0
					var uj: = _uj_repulo(pakli_hely, KIN_M)
					var u: = uj.repul(veg + kozepe, 0.55, -1.0, 40.0)
					u.tween_callback(func():
						uj.queue_free()
						g.modulate.a = 1.0
						_frissit())
			else:
				g.position = veg + Vector2(KIN_D, 0)
				g.create_tween().tween_property(g, "position", veg, 0.35).set_delay(0.2).set_trans(Tween.TRANS_CUBIC)
	if _sajat_e(ki) and _en_jovok():
		_kez.modulate.a = 0.0
		tw.tween_callback(func():
			r.queue_free()
			_kez.modulate.a = 1.0)
	else:
		_tartott = r
		tw.tween_callback(func(): r.lebeg = true)
func _lerakas_mozdulat(e: Dictionary) -> void:
	var ki: = int(e["ki"])
	var t: = _tabla_of(ki)
	var p: = Vector2i(int(e["x"]), int(e["y"]))
	_anim = 1.75
	_kez.modulate.a = 1.0
	t.takaras = e["regi"]
	_frissit()
	var r: Repulo = _tartott if is_instance_valid(_tartott) else null
	_tartott = null
	if r == null:
		r = _uj_repulo(_kez_pont(ki), 100, e["mezok"])
	r.lebeg = false
	r.mezok = e["mezok"]
	r.queue_redraw()
	var cel: = _asztal_pont(t, t.mezo_hely(p).position + t.mezo_hely(p).size)
	var tw: = r.repul(cel, 0.6, t.mezo_hely(p).size.x * 2.0, 70.0)
	tw.tween_callback(func():
		r.queue_free()
		t.takaras = null
		t.queue_redraw()
		Hang.szol("lap", 0.8)
		Hang.csirke(0.05)
		_hatas(e))
func _hatas(e: Dictionary) -> void:
	var jk: Array = a["jatekosok"]
	var ki: = int(e["ki"])
	if int(e["arany"]) > 0:
		Hang.szol("erme", 1.0, 0.1)
		_naplo.append(Nyelv.t("nap_arany", [jk[ki]["nev"], int(e["arany"])]))
		_lebeg(ki, "+%d" % int(e["arany"]), Color("ffd34d"), -80.0)
	var honnan: = _tabla_of(ki)
	var kiindulas: = _asztal_pont(honnan, honnan.size / 2.0)
	var tam: = Szabaly.ero(jk[ki]["tabla"])
	var sebek: = { }
	for s in e["sebek"]:
		sebek[int(s[0])] = int(s[1])
	if tam[Szabaly.KARD] > 0 or tam[Szabaly.VARAZS] > 0:
		Hang.csirke(0.1)
		if tam[Szabaly.KARD] > 0:
			Hang.szol("kard", randf_range(0.92, 1.08))
		if tam[Szabaly.VARAZS] > 0:
			Hang.szol("varazs", randf_range(0.92, 1.08), 0.12)
	for i in jk.size():
		if i == ki or(int(jk[i]["elet"]) <= 0 and not sebek.has(i)) or tam[0] + tam[1] <= 0:
			continue
		var ved: = Szabaly.ero(jk[i]["tabla"])
		var kard_vedve: = mini(tam[Szabaly.KARD], ved[Szabaly.PAJZS])
		var var_vedve: = mini(tam[Szabaly.VARAZS], ved[Szabaly.VEDO])
		var d: = int(sebek.get(i, 0))
		if d > 0:
			_naplo.append(Nyelv.t("nap_seb", [jk[i]["nev"], d]))
		_lovedek(kiindulas, i, d, kard_vedve, var_vedve, "kard" if tam[0] >= tam[1] else "varazs")
	for s in e["toltes"]:
		_naplo.append(Nyelv.t("nap_tolt", [jk[int(s[0])]["nev"], int(s[1])]))
		_lebeg(int(s[0]), "+%d" % int(s[1]), Color("7dff8a"), 70.0)
	_frissit()
func _lovedek(honnan: Vector2, cel_i: int, d: int, kard_vedve: int, var_vedve: int, figura: String) -> void:
	var cel_t: = _tabla_of(cel_i)
	var cel: = _asztal_pont(cel_t, cel_t.size / 2.0)
	var c: = _uj_repulo(honnan, 70)
	c.kep = Rajz.kep(figura)
	var tw: = c.repul(cel, 0.55, 96.0, 130.0)
	tw.tween_callback(func():
		c.queue_free()
		if kard_vedve > 0:
			Hang.szol("pajzs", randf_range(0.92, 1.08))
			_villan(cel, "pajzs")
		if var_vedve > 0:
			Hang.szol("bura", randf_range(0.95, 1.05), 0.08)
			_villan(cel, "vedo")
		if d > 0:
			Hang.szol("utes", 1.0, 0.18)
			Hang.csirke(0.3)
			_lebeg(cel_i, "−%d" % d, Color("ff6b5e"))
			_razkodas(cel_t)
		else:
			_lebeg(cel_i, Nyelv.t("vedve"), Color("ffe27a"))
		_frissit())
func _villan(hol: Vector2, figura: String) -> void:
	var v: = _uj_repulo(hol, 100)
	v.kep = Rajz.kep(figura)
	v.scale = Vector2.ONE * 0.3
	var tw: = v.create_tween()
	tw.tween_property(v, "scale", Vector2.ONE * 1.25, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(v, "modulate:a", 0.0, 0.45).set_delay(0.25)
	tw.tween_callback(v.queue_free)
func _razkodas(t: Control) -> void:
	var x: = t.position.x
	var tw: = t.create_tween()
	for d in[12.0, -10.0, 7.0, -4.0, 0.0]:
		tw.tween_property(t, "position:x", x + d, 0.05)
func _lebeg(i: int, szoveg: String, szin: Color, oldal: = 0.0) -> void:
	if not jatek_fut:
		return
	var t: = _tabla_of(i)
	var hol: = _asztal_pont(t, t.size / 2.0) - Vector2(30 - oldal, 20)
	var l: = _cimke(_alap, szoveg, 38)
	l.add_theme_color_override("font_color", szin)
	l.position = hol
	l.z_index = 20
	var tw: = l.create_tween()
	tw.tween_property(l, "position:y", hol.y - 70, 1.3)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.3).set_delay(0.4)
	tw.tween_callback(l.queue_free)
func _fedo_nyit() -> VBoxContainer:
	_fedo_zar()
	_fedo = ColorRect.new()
	_fedo.color = Color(0, 0, 0, 0.55)
	_fedo.z_index = 30
	_lap.add_child(_fedo)
	_fedo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return _panel(_fedo, 520)
func _fedo_zar() -> void:
	szunet = false
	if _fedo:
		_fedo.queue_free()
	_fedo = null
func _szunet_menu() -> void:
	if not jatek_fut or a["vege"]:
		return
	var v: = _fedo_nyit()
	szunet = true
	_cimke(v, Nyelv.t("menu"), 28)
	if mod != "vendeg":
		_cimke(v, Nyelv.t("mentve"), 15).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if mod != "helyi":
		_cimke(v, "%s: %s" % [Nyelv.t("kod"), Halo.kod], 20)
	_gomb(v, Nyelv.t("tovabb_jatek"), _fedo_zar)
	_gomb(v, Nyelv.t("szabaly"), func():
		var sz: = _fedo_nyit()
		szunet = true
		_szabaly_tartalom(sz)
		_gomb(sz, Nyelv.t("tovabb_jatek"), _fedo_zar))
	var zene: = HSlider.new()
	zene.max_value = 1.0
	zene.step = 0.05
	zene.value = float(Adat.beall["zene"])
	zene.value_changed.connect(func(x): Adat.beall["zene"] = x ; Adat.ment_beall() ; Hang.hangero())
	_sor(v, Nyelv.t("zene"), zene)
	_gomb(v, Nyelv.t("mentes_kilep" if mod != "vendeg" else "vissza"), func():
		_ment()
		_fomenu())
func _vege_kepernyo() -> void:
	if not _stat_kesz:
		_stat_kesz = true
		var uj_cimek: Array = Adat.meccs_vege(a, 0 if mod == "helyi" else en)
		for k in uj_cimek.size():
			var c: Dictionary = Adat.CIMEK[uj_cimek[k]]
			_ertesites(Nyelv.t("cim_uj", [Nyelv.t(c["kulcs"])]), c["szin"], 1.0 + 4.5 * k)
	var v: = _fedo_nyit()
	var ny: = int(a["nyertes"])
	_cimke(v, Nyelv.t("dontetlen") if ny < 0 else Nyelv.t("nyert", [a["jatekosok"][ny]["nev"]]), 34).add_theme_color_override("font_color", Color("ffcf5a"))
	_cimke(v, "%s  •  %s" % [Nyelv.t("kor", [int(a["kor"])]), Nyelv.t("ido", [_ido_szoveg(float(a["ido"]))])], 18)
	for j in a["jatekosok"]:
		_cimke(v, Nyelv.t("vege_sor", [j["nev"], int(j["elet"]), int(j["sebzett"]), int(j["lapok"]), int(j["aranyossz"])]), 15).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if mod != "vendeg":
		_gomb(v, Nyelv.t("ujra"), _indit_uj)
	_gomb(v, Nyelv.t("menu"), _fomenu)
	Hang.szol("kukorek", 1.0, 0.8)
func _process(delta: float) -> void:
	if Halo.bent:
		_sziv_t += delta
		if _sziv_t >= 3.0:
			_sziv_t = 0.0
			if mod == "gazda":
				Halo.kuld({ "t": "el_g" })
			elif mod == "vendeg":
				if jatek_fut:
					Halo.kuld(Alairas.alair(Halo.kod, { "t": "el" }))
				else:
					Halo.kuld(_be_uzenet())
	if mod == "vendeg" and Halo.aktiv:
		_gazda_csend += delta
		if _gazda_csend > (30.0 if jatek_fut else 14.0) and not(jatek_fut and a["vege"]):
			_fomenu(Nyelv.t("h_bontva" if jatek_fut else "h_nincs"))
			return
	if mod == "gazda" and jatek_fut and Halo.bent:
		for i in helyek.size():
			var h: Dictionary = helyek[i]
			if h["tipus"] != "tavoli":
				continue
			_latott[h["azon"]] = float(_latott.get(h["azon"], 0.0)) + delta
			if _latott[h["azon"]] > 25.0:
				h["tipus"] = "kiesett"
				_naplo.append(Nyelv.t("kiesett", [h["nev"]]))
				_allapot_kuld({ })
				_frissit()
	if jatek_fut and _anim > 0.0:
		_anim -= delta
		if _anim <= 0.0:
			_frissit()
	if not jatek_fut or a.is_empty() or a["vege"] or(szunet and mod == "helyi"):
		return
	var jel: = Vector2i(int(a["soron"]), int(a["kor"]))
	if jel != _kor_jel:
		_kor_jel = jel
		_kor_t = 0.0
	_kor_t += delta
	if mod != "vendeg":
		a["ido"] = float(a["ido"]) + delta
	_fejlec_frissit()
	if mod == "vendeg":
		a["ido"] = float(a["ido"]) + delta
	# a lépésidő is csak akkor íródik újra, ha a kijelzett másodperc változik
	var mp: = int(maxf(0.0, _korido - _kor_t)) if _korido > 0 else int(_kor_t)
	if mp != _idozito_jel:
		_idozito_jel = mp
		_idozito.text = Nyelv.t("lepesido") + " " + _ido_szoveg(mp)
	if mod == "vendeg" or(mod == "gazda" and not Halo.bent):
		return
	var tipus: String = helyek[int(a["soron"])]["tipus"]
	if tipus in["gep", "kiesett"]:
		if _anim <= 0.0:
			_gep_t += delta
		if _gep_t > _gep_var:
			_gep_t = 0.0
			_gep_emberien()
	elif _korido > 0 and _kor_t > _korido:
		_kor_t = 0.0
		if int(a["kezben"]) < 0:
			_gep_lep()
		_gep_lep()
func _gep_lep() -> void:
	if a["vege"]:
		return
	if int(a["kezben"]) < 0:
		_huz(Szabaly.gep_huzas(a, int(Adat.beall["szint"])))
	else:
		var l: = Szabaly.legjobb(a, int(a["kezben"]), Szabaly.GEP_SAV[clampi(int(Adat.beall["szint"]), 0, 2)])
		_lerak(l["p"], int(l["forg"]))
func _gep_emberien() -> void:
	if int(a["kezben"]) < 0:
		_gep_lep()
		return
	if _gep_terv.is_empty():
		_gep_terv = Szabaly.legjobb(a, int(a["kezben"]), Szabaly.GEP_SAV[clampi(int(Adat.beall["szint"]), 0, 2)])
	if _forg != int(_gep_terv["forg"]):
		_forg = (_forg + 1) % 4
		_gep_var = randf_range(0.3, 0.55)
		if mod == "gazda":
			Halo.kuld({ "t": "forg", "f": _forg, "i": int(a["soron"]) })
		_tartott_forgat()
		return
	var terv: = _gep_terv
	_gep_terv = { }
	_lerak(terv["p"], int(terv["forg"]))
func _kepernyokep(fajl: String, args: PackedStringArray) -> void:
	Adat.mappa = "user://proba_"
	if "--asztal" in args:
		mod = "helyi"
		helyek = [{ "tipus": "ember", "nev": "Olivér", "azon": "" }]
		Adat.beall["elet"] = 100
		for n in["Kotkoda", "Tarajos", "Pipi néni"]:
			helyek.append({ "tipus": "gep", "nev": n, "azon": "" })
		_indit_uj()
		for i in 13:
			if a["vege"]:
				break
			_gep_lep()
		while int(a["soron"]) != 0 and not a["vege"]:
			_gep_lep()
		if not a["vege"] and int(a["kezben"]) < 0:
			_huz(-1)
			var h: = Szabaly.helyek(a["jatekosok"][0]["tabla"])
			_sajat_tabla.szellem = h[h.size() / 2]
			_sajat_tabla.queue_redraw()
			_sajat_frissit()
	await get_tree().create_timer(4.5).timeout
	get_viewport().get_texture().get_image().save_png(fajl)
	get_tree().quit()
func _halo_proba(kod: String, gazda: bool) -> void:
	Adat.mappa = "user://proba_"
	Alairas.fajlt_valt("user://proba_kulcs_%s.key" % ("gazda" if gazda else "vendeg"))
	Adat.beall["nev"] = "Gazda" if gazda else "Vendég"
	Adat.beall["elet"] = 15
	Adat.beall["korido"] = 0
	if gazda:
		mod = "gazda"
		en = 0
		helyek = [{ "tipus": "ember", "nev": "Gazda", "azon": Alairas.azon() }]
		Halo.csatlakozik(kod)
		_varakozo()
	else:
		_csatlakozas(kod)
	var eltelt: = 0.0
	var lepes: = 0
	while eltelt < 80.0:
		await get_tree().create_timer(0.4).timeout
		eltelt += 0.4
		if gazda and not jatek_fut and helyek.size() == 2:
			_indit_uj()
		if not jatek_fut:
			continue
		if a["vege"]:
			break
		if _en_jovok() and _anim <= 0.0:
			lepes += 1
			if int(a["kezben"]) < 0:
				_huz_kattintas(-1)
			else:
				var l: = Szabaly.legjobb(a, int(a["kezben"]))
				_forg = int(l["forg"])
				_lerak_kattintas(l["p"])
			await get_tree().create_timer(0.8).timeout
			eltelt += 0.8
	var sor: = "nincs játék"
	if not a.is_empty():
		sor = "vége=%s kör=%d nyertes=%d élet=%s" % [a["vege"], int(a["kor"]), int(a["nyertes"]), str(a["jatekosok"].map(func(j): return int(j["elet"])))]
	print("[proba %s] saját lépés: %d; %s" % ["gazda" if gazda else "vendég", lepes, sor])
	await get_tree().create_timer(2.5).timeout
	get_tree().quit()
