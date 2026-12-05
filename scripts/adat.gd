extends Node
var mappa: = "user://"
var beall: = { "nev": "", "nyelv": "", "zene": 0.5, "hang": 0.8, "teljes": false,
	"elet": 30, "toltes": 1, "korido": 0, "azon": "", "szint": 0, "kezdes": 0, "ikon": 0, "segit": true, "allat": "csirke", "cim": -1 }
var stat: = { }
const STAT_ALAP: = { "jatszott": 0, "nyert": 0, "sebzes": 0, "legnagyobb": 0, "lapok": 0,
	"arany": 0, "toltes": 0, "ido": 0.0, "leggyorsabb": 0.0 }
func _ready() -> void:
	_regi_mappa_atvetele()
	betolt()
## A játék korábbi neve Tollas Végzet volt, az asztali változat adatai (beállítás, statisztika, a launcher fiok.json-ja)
## a régi nevű mappában lehetnek. Az új mappába másoljuk, ami ott nincs (vagy régebbi), utána a régit töröljük.
## Ha valami nem sikerül, a régi mappa megmarad, és a következő induláskor újra próbáljuk.
const REGI_MAPPA: = "Tollas Végzet"
func _regi_mappa_atvetele() -> void:
	if OS.has_feature("web") or OS.has_feature("android") or OS.has_feature("ios"):
		return
	var uj: = OS.get_user_data_dir()
	var regi: = uj.get_base_dir().path_join(REGI_MAPPA)
	if regi.simplify_path() == uj.simplify_path() or not DirAccess.dir_exists_absolute(regi):
		return
	if _masol(regi, uj):
		_torol(regi)
func _masol(honnan: String, hova: String) -> bool:
	var d: = DirAccess.open(honnan)
	if d == null:
		return false
	DirAccess.make_dir_recursive_absolute(hova)
	var jo: = true
	for f in d.get_files():
		var cel: = hova.path_join(f)
		var forras: = honnan.path_join(f)
		if FileAccess.file_exists(cel) and FileAccess.get_modified_time(cel) >= FileAccess.get_modified_time(forras):
			continue
		if DirAccess.copy_absolute(forras, cel) != OK:
			jo = false
	for sub in d.get_directories():
		if sub == "logs":
			continue
		if not _masol(honnan.path_join(sub), hova.path_join(sub)):
			jo = false
	return jo
func _torol(utvonal: String) -> void:
	var d: = DirAccess.open(utvonal)
	if d == null:
		return
	for f in d.get_files():
		DirAccess.remove_absolute(utvonal.path_join(f))
	for sub in d.get_directories():
		_torol(utvonal.path_join(sub))
	DirAccess.remove_absolute(utvonal)
func betolt() -> void:
	var b: = _olvas("beallitas.json")
	for k in beall:
		if b.has(k) and(typeof(b[k]) == typeof(beall[k]) or(typeof(beall[k]) != TYPE_STRING and typeof(b[k]) == TYPE_FLOAT)):
			beall[k] = type_convert(b[k], typeof(beall[k]))
	if beall["nyelv"] == "":
		var n: = OS.get_locale_language()
		beall["nyelv"] = n if n in Nyelv.NYELVEK else "en"
	if beall["azon"] == "":
		beall["azon"] = "%08x%08x" % [randi(), randi()]
		ment_beall()
	Nyelv.aktualis = beall["nyelv"]
	stat = STAT_ALAP.duplicate()
	var s: = _olvas("statisztika.json")
	for k in stat:
		if s.has(k) and (s[k] is float or s[k] is int):
			stat[k] = maxf(0.0, float(s[k]))
func nev() -> String:
	var n: String = str(beall["nev"]).strip_edges()
	return n if n != "" else Nyelv.t("jatekos")
## Olvasás: ha a fájl hiányzik vagy sérült (pl. írás közben ment el az áram), az előző változat (.bak) jön
func _olvas(f: String) -> Dictionary:
	for p in[mappa + f, mappa + f + ".bak"]:
		var d: = _olvas_egy(p)
		if not d.is_empty():
			return d
	return { }
func _olvas_egy(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return { }
	var j: = JSON.new()   # nem JSON.parse_string: a sérült fájl ne írjon hibát a naplóba, csak üres legyen
	if j.parse(FileAccess.get_file_as_string(p)) != OK:
		return { }
	return j.data if j.data is Dictionary else { }
## Biztonságos írás: előbb .tmp-be, visszaolvasva ellenőrizzük, a régi fájl .bak lesz, csak utána nevezzük át.
## Ha bármelyik lépés elakad, a régi fájl (vagy a .bak) épen marad.
func _ir(f: String, d: Dictionary) -> bool:
	var cel: = mappa + f
	var tmp: = cel + ".tmp"
	var bak: = cel + ".bak"
	var szoveg: = JSON.stringify(d)
	var fa: = FileAccess.open(tmp, FileAccess.WRITE)
	if fa == null:
		return false
	fa.store_string(szoveg)
	var hiba: = fa.get_error()
	fa.close()
	if hiba != OK or FileAccess.get_file_as_string(tmp) != szoveg:
		DirAccess.remove_absolute(tmp)
		return false
	if FileAccess.file_exists(cel):
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		if DirAccess.rename_absolute(cel, bak) != OK:
			DirAccess.remove_absolute(cel)
	if DirAccess.rename_absolute(tmp, cel) != OK:
		# átnevezés nem ment: a .bak-ot visszatesszük, hogy legyen épp fájl
		if not FileAccess.file_exists(cel) and FileAccess.file_exists(bak):
			DirAccess.copy_absolute(bak, cel)
		return false
	return true
func ment_beall() -> void:
	_ir("beallitas.json", beall)
## Visszaadja az ezzel a meccsel megnyílt címek sorszámait (a felugró értesítéshez)
func meccs_vege(allapot: Dictionary, en: int) -> Array:
	if en < 0 or en >= allapot["jatekosok"].size():
		return []
	var elotte: = cim_nyitott()
	var j: Dictionary = allapot["jatekosok"][en]
	var ido: = float(allapot["ido"])
	stat["jatszott"] += 1
	if int(allapot["nyertes"]) == en:
		stat["nyert"] += 1
		if stat["leggyorsabb"] <= 0.0 or ido < stat["leggyorsabb"]:
			stat["leggyorsabb"] = ido
	stat["sebzes"] += float(j["sebzett"])
	stat["legnagyobb"] = maxf(stat["legnagyobb"], float(j["legnagyobb"]))
	stat["lapok"] += float(j["lapok"])
	stat["arany"] += float(j["aranyossz"])
	stat["toltes"] += float(j["toltott"])
	stat["ido"] += ido
	_ir("statisztika.json", stat)
	return range(elotte, cim_nyitott())
func stat_torol() -> void:
	stat = STAT_ALAP.duplicate()
	_ir("statisztika.json", stat)
func ment_jatek(mentes: Dictionary) -> void:
	_ir("mentes.json", mentes)
func mentett_jatek() -> Dictionary:
	var d: = _olvas("mentes.json")
	if not mentes_ervenyes(d) or bool(d["allapot"]["vege"]):
		return { }
	return d
func torol_mentes() -> void:
	for p in[mappa + "mentes.json", mappa + "mentes.json.bak", mappa + "mentes.json.tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

## A mentett játék szerkezetének ellenőrzése: egy sérült/kézzel átírt fájl ne döntse össze a menüt
const _SZAM: = -1
const ALLAPOT_MEZOK: = { "jatekosok": TYPE_ARRAY, "pakli": TYPE_ARRAY, "kinalat": TYPE_ARRAY, "soron": _SZAM, "kor": _SZAM,
	"kezben": _SZAM, "max_elet": _SZAM, "toltes": _SZAM, "vege": TYPE_BOOL, "nyertes": _SZAM, "ido": _SZAM, "lepes": _SZAM }
const JATEKOS_MEZOK: = { "nev": TYPE_STRING, "elet": _SZAM, "arany": _SZAM, "tabla": TYPE_DICTIONARY, "sebzett": _SZAM,
	"lapok": _SZAM, "aranyossz": _SZAM, "toltott": _SZAM, "legnagyobb": _SZAM }
static func _tipus_jo(v: Variant, tipus: int) -> bool:
	return (v is int or v is float) if tipus == _SZAM else typeof(v) == tipus
static func _mezok_jok(d: Variant, mezok: Dictionary) -> bool:
	if not d is Dictionary:
		return false
	for k in mezok:
		if not d.has(k) or not _tipus_jo(d[k], mezok[k]):
			return false
	return true
static func mentes_ervenyes(d: Variant) -> bool:
	if not d is Dictionary or not _mezok_jok(d.get("allapot"), ALLAPOT_MEZOK) or not d.get("helyek") is Array:
		return false
	var a: Dictionary = d["allapot"]
	var helyek: Array = d["helyek"]
	if a["jatekosok"].size() < 2 or a["jatekosok"].size() != helyek.size():
		return false
	if int(a["soron"]) < 0 or int(a["soron"]) >= helyek.size():
		return false
	for h in helyek:
		if not h is Dictionary or not h.get("tipus") is String or not h.get("nev") is String or not h.get("azon") is String:
			return false
	for j in a["jatekosok"]:
		if not _mezok_jok(j, JATEKOS_MEZOK):
			return false
		for k in j["tabla"]:
			var mezo: Variant = j["tabla"][k]
			if not k is String or k.get_slice_count(",") != 2 or not mezo is Array or mezo.size() != 2 \
				or not _tipus_jo(mezo[0], _SZAM) or not _tipus_jo(mezo[1], _SZAM):
				return false
	for lista in[a["pakli"], a["kinalat"]]:
		for x in lista:
			if not _tipus_jo(x, _SZAM):
				return false
	for k in["en", "korido"]:
		if d.has(k) and not _tipus_jo(d[k], _SZAM):
			return false
	return true

## Címek (csak díszítés, a játékra nincs hatásuk): a győzelmek száma nyitja őket.
## A várószobában a név mellett látszanak, a figurát a cím színű keret veszi körül.
const CIMEK: = [
	{ "gyozelem": 1, "kulcs": "cim_1", "szin": Color("cd8b4e") },
	{ "gyozelem": 5, "kulcs": "cim_5", "szin": Color("c9d2dc") },
	{ "gyozelem": 10, "kulcs": "cim_10", "szin": Color("ffcf5a") },
	{ "gyozelem": 25, "kulcs": "cim_25", "szin": Color("5fd38a") },
	{ "gyozelem": 50, "kulcs": "cim_50", "szin": Color("ff6f5e") },
	{ "gyozelem": 100, "kulcs": "cim_100", "szin": Color("c98cff") },
]
const CIM_LEGJOBB: = -1   # beall["cim"]: -1 = a legjobb megnyitott, -2 = semmi, 0.. = a választott
const CIM_NINCS: = -2
func cim_nyitott() -> int:
	var n: = 0
	for c in CIMEK:
		if float(stat.get("nyert", 0.0)) >= c["gyozelem"]:
			n += 1
	return n
## A kirakott cím sorszáma (-1: nincs)
func cim_index() -> int:
	var v: = int(beall["cim"])
	var nyitott: = cim_nyitott()
	if v == CIM_NINCS:
		return -1
	if v >= 0 and v < nyitott:
		return v
	return nyitott - 1
## Hálózatról jött címsorszám: csak érvényes egész lehet
static func cim_ervenyes(v: Variant) -> int:
	if not (v is int or v is float):
		return -1
	var i: = int(v)
	return i if i >= 0 and i < CIMEK.size() else -1
