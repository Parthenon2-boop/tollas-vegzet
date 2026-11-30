extends Node
var mappa: = "user://"
var beall: = { "nev": "", "nyelv": "", "zene": 0.5, "hang": 0.8, "teljes": false,
	"elet": 30, "toltes": 1, "korido": 0, "azon": "", "szint": 0, "kezdes": 0, "ikon": 0, "segit": true, "allat": "csirke" }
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
		if s.has(k):
			stat[k] = float(s[k])
func nev() -> String:
	var n: String = str(beall["nev"]).strip_edges()
	return n if n != "" else Nyelv.t("jatekos")
func _olvas(f: String) -> Dictionary:
	var p: = mappa + f
	if not FileAccess.file_exists(p):
		return { }
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else { }
func _ir(f: String, d: Dictionary) -> void:
	var fa: = FileAccess.open(mappa + f, FileAccess.WRITE)
	if fa:
		fa.store_string(JSON.stringify(d))
func ment_beall() -> void:
	_ir("beallitas.json", beall)
func meccs_vege(allapot: Dictionary, en: int) -> void:
	if en < 0 or en >= allapot["jatekosok"].size():
		return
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
func stat_torol() -> void:
	stat = STAT_ALAP.duplicate()
	_ir("statisztika.json", stat)
func ment_jatek(mentes: Dictionary) -> void:
	_ir("mentes.json", mentes)
func mentett_jatek() -> Dictionary:
	var d: = _olvas("mentes.json")
	if not d.has("allapot") or d["allapot"].get("vege", true):
		return { }
	return d
func torol_mentes() -> void:
	if FileAccess.file_exists(mappa + "mentes.json"):
		DirAccess.remove_absolute(mappa + "mentes.json")
