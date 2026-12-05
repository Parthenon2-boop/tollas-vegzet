extends SceneTree
## Fej nélküli próbák (hálózat és ablak nélkül):
##   godot --headless --audio-driver Dummy --path . -s res://tests/teszt.gd
## Kilépési kód: 0 = minden jó, 1 = valami elbukott.
var _hibak: = 0
var _db: = 0

func _ok(feltetel: bool, mi: String) -> void:
	_db += 1
	if feltetel:
		print("  ok   ", mi)
	else:
		_hibak += 1
		print("  HIBA ", mi)

func _initialize() -> void:
	await process_frame
	var adat: Node = root.get_node("Adat")
	var regi_mappa: String = adat.mappa
	adat.mappa = "user://teszt_"
	_alairas_probak()
	_gazda_probak()
	_mentes_probak(adat)
	_cim_probak(adat)
	adat.mappa = regi_mappa
	for nev in["anna", "bela", "cel", "gazda"]:
		DirAccess.remove_absolute("user://teszt_kulcs_%s.key" % nev)
	Alairas.fajlt_valt("user://jatekos_kulcs.key")
	print("%d próba, %d hiba" % [_db, _hibak])
	quit(1 if _hibak > 0 else 0)

## Két „játékos” kulcsa (külön fájlban, mint két gépen)
func _kulcs(nev: String) -> Dictionary:
	Alairas.fajlt_valt("user://teszt_kulcs_%s.key" % nev)
	return { "azon": Alairas.azon(), "kulcs": Alairas.nyilvanos() }
func _uzenet(nev: String, kod: String, m: Dictionary) -> Dictionary:
	Alairas.fajlt_valt("user://teszt_kulcs_%s.key" % nev)
	var al: = Alairas.alair(kod, m)
	# a továbbítón át JSON-ként megy: a számokból lebegőpontos lesz
	return JSON.parse_string(JSON.stringify(al))

func _alairas_probak() -> void:
	print("Aláírás:")
	var anna: = _kulcs("anna")
	var bela: = _kulcs("bela")
	_ok(anna["azon"] != "" and anna["azon"] != bela["azon"], "két játékosnak két azonosítója van")
	_ok(Alairas.kulcs_jo(anna["azon"], anna["kulcs"]), "a saját nyilvános kulcs az azonosítóhoz tartozik")
	_ok(not Alairas.kulcs_jo(anna["azon"], bela["kulcs"]), "más kulccsal nem lehet valaki azonosítóját felvenni")
	var hely: = { "azon": anna["azon"], "kulcs": anna["kulcs"], "n": 0 }
	var lep: = _uzenet("anna", "ABC234", { "t": "lep", "act": "rak", "x": -2, "y": 3, "f": 1 })
	_ok(Alairas.ellenoriz("ABC234", hely, lep), "Anna aláírt lépése elfogadva")
	_ok(not Alairas.ellenoriz("ABC234", hely, lep), "ugyanaz a lépés másodszor (visszajátszás) elutasítva")
	var lep2: = _uzenet("anna", "ABC234", { "t": "lep", "act": "rak", "x": 1, "y": 1, "f": 0 })
	var atirt: = lep2.duplicate()
	atirt["x"] = 5
	_ok(not Alairas.ellenoriz("ABC234", hely.duplicate(), atirt), "átírt tartalmú lépés elutasítva")
	_ok(not Alairas.ellenoriz("XYZ999", hely.duplicate(), lep2), "másik szoba lépése elutasítva")
	_ok(Alairas.ellenoriz("ABC234", hely, lep2), "Anna következő lépése elfogadva")
	# Béla Anna nevében: a saját kulcsával aláír, de Anna (nyilvános) azonosítóját írja bele
	var hamis: = _uzenet("bela", "ABC234", { "t": "lep", "act": "huz", "h": 0 })
	hamis["azon"] = anna["azon"]
	_ok(not Alairas.ellenoriz("ABC234", hely, hamis), "Béla nem léphet Anna helyett (hamis azonosító)")
	var hamis_ikon: = _uzenet("bela", "ABC234", { "t": "ikon", "ikon": 2 })
	hamis_ikon["azon"] = anna["azon"]
	_ok(not Alairas.ellenoriz("ABC234", hely, hamis_ikon), "Béla nem cserélheti Anna figuráját")
	var alairas_nelkul: = { "t": "lep", "azon": anna["azon"], "act": "huz", "h": 0, "n": 9e12 }
	_ok(not Alairas.ellenoriz("ABC234", hely, alairas_nelkul), "aláírás nélküli lépés elutasítva")
	var szemet: = lep2.duplicate()
	szemet["al"] = 12
	szemet["n"] = "x"
	_ok(not Alairas.ellenoriz("ABC234", hely, szemet), "rossz típusú mezők nem okoznak hibát")

## A gazda üzenetkezelője (main.gd) a valódi jelenettel, hálózat nélkül
func _gazda_probak() -> void:
	print("Gazda üzenetkezelő:")
	var main: Control = load("res://main.tscn").instantiate()
	root.add_child(main)
	var halo: Node = root.get_node("Halo")
	halo.kod = "ABC234"
	var anna: = _kulcs("anna")
	var bela: = _kulcs("bela")
	_kulcs("gazda")
	main.mod = "gazda"
	main.en = 0
	main.helyek = [{ "tipus": "ember", "nev": "Gazda", "azon": Alairas.azon(), "ikon": 0 }]
	main._halo_uzenet(_uzenet("anna", "ABC234", { "t": "be", "nev": "Anna", "v": halo.PROTOKOLL, "ikon": 1, "cim": -1, "kulcs": anna["kulcs"] }))
	main._halo_uzenet(_uzenet("bela", "ABC234", { "t": "be", "nev": "Béla", "v": halo.PROTOKOLL, "ikon": 2, "cim": 0, "kulcs": bela["kulcs"] }))
	_ok(main.helyek.size() == 3, "két vendég beült (aláírt belépés)")
	# Béla a saját kulcsát Anna azonosítójával próbálja beküldeni (helyfoglalás más nevében)
	var cel: = _kulcs("cel")
	var foglal: = _uzenet("bela", "ABC234", { "t": "be", "nev": "Cél", "v": halo.PROTOKOLL, "ikon": 3, "cim": -1, "kulcs": bela["kulcs"] })
	foglal["azon"] = cel["azon"]
	main._halo_uzenet(foglal)
	_ok(main.helyek.size() == 3, "más azonosítójával nem lehet beülni")
	var hamis_ikon: = _uzenet("bela", "ABC234", { "t": "ikon", "ikon": 3 })
	hamis_ikon["azon"] = anna["azon"]
	main._halo_uzenet(hamis_ikon)
	_ok(int(main.helyek[1]["ikon"]) == 1, "hamisított figuraváltás elutasítva")
	main._halo_uzenet(_uzenet("anna", "ABC234", { "t": "ikon", "ikon": 3 }))
	_ok(int(main.helyek[1]["ikon"]) == 3, "Anna saját figuraváltása elfogadva")
	# játék indítása: Anna jön
	main._indit_uj()
	main._fedo_zar()
	main.a["soron"] = 1
	main.a["kezben"] = -1
	var lepes: = int(main.a["lepes"])
	var hamis: = _uzenet("bela", "ABC234", { "t": "lep", "act": "huz", "h": -1 })
	hamis["azon"] = anna["azon"]
	main._halo_uzenet(hamis)
	_ok(int(main.a["kezben"]) < 0 and int(main.a["lepes"]) == lepes, "Béla hamis lépése Anna helyett elutasítva")
	main._halo_uzenet(_uzenet("anna", "ABC234", { "t": "lep", "act": "huz", "h": -1 }))
	_ok(int(main.a["kezben"]) >= 0, "Anna saját húzása elfogadva")
	main._halo_uzenet(_uzenet("bela", "ABC234", { "t": "lep", "act": "huz", "h": -1 }))
	_ok(int(main.a["soron"]) == 1, "Béla nem léphet, amikor nem ő jön")
	# Android vissza gomb játékban: szünetmenü, újra: bezárja
	main._vissza_gomb()
	_ok(main.szunet, "vissza gomb játékban: szünetmenü")
	main._vissza_gomb()
	_ok(not main.szunet, "vissza gomb a szünetmenüben: bezárja")
	main._fomenu()
	main._stat_menu()
	main._vissza_gomb()
	_ok(main._vissza.is_valid() == false, "vissza gomb almenüben: főmenü")
	main.queue_free()
	halo.kod = ""

func _mentes_probak(adat: Node) -> void:
	print("Mentés:")
	for f in["proba.json", "proba.json.bak", "proba.json.tmp", "mentes.json", "mentes.json.bak"]:
		DirAccess.remove_absolute(adat.mappa + f)
	_ok(adat._ir("proba.json", { "v": 1 }), "első írás")
	_ok(adat._ir("proba.json", { "v": 2 }), "második írás")
	_ok(int(adat._olvas("proba.json").get("v", 0)) == 2, "a legújabb olvasható")
	_ok(FileAccess.file_exists(adat.mappa + "proba.json.bak"), "az előző változat .bak-ként megmaradt")
	_ok(not FileAccess.file_exists(adat.mappa + "proba.json.tmp"), "nem maradt .tmp")
	# félbeszakadt írás: a fő fájl csonka
	var f: = FileAccess.open(adat.mappa + "proba.json", FileAccess.WRITE)
	f.store_string("{\"v\": 3, \"csonk")
	f.close()
	_ok(int(adat._olvas("proba.json").get("v", 0)) == 1, "sérült fő fájl esetén a .bak töltődik")
	DirAccess.remove_absolute(adat.mappa + "proba.json")
	_ok(int(adat._olvas("proba.json").get("v", 0)) == 1, "hiányzó fő fájl esetén a .bak töltődik")
	# sérült mentett játékok: a menü ne omoljon össze
	var rosszak: Array = [
		{ "allapot": "szöveg" },
		{ "allapot": { "vege": false }, "helyek": [] },
		{ "allapot": { "jatekosok": "x", "vege": false }, "helyek": [{ }, { }] },
		{ "allapot": [], "helyek": 5 },
	]
	var jo_a: = Szabaly.uj([{ "nev": "A" }, { "nev": "B", "gep": true }], 30, 1, 42)
	var jo: Dictionary = JSON.parse_string(JSON.stringify({ "allapot": jo_a, "helyek": [
		{ "tipus": "ember", "nev": "A", "azon": "" }, { "tipus": "gep", "nev": "B", "azon": "" }], "en": 0 }))
	var rossz_tabla: Dictionary = jo.duplicate(true)
	rossz_tabla["allapot"]["jatekosok"][0]["tabla"]["0,0"] = "lyuk"
	rosszak.append(rossz_tabla)
	var rossz_soron: Dictionary = jo.duplicate(true)
	rossz_soron["allapot"]["soron"] = 7
	rosszak.append(rossz_soron)
	for i in rosszak.size():
		adat.ment_jatek(rosszak[i])
		DirAccess.remove_absolute(adat.mappa + "mentes.json.bak")
		_ok(adat.mentett_jatek().is_empty(), "sérült mentés #%d elutasítva" % i)
	adat.torol_mentes()
	adat.ment_jatek(jo)
	_ok(not adat.mentett_jatek().is_empty(), "ép mentés betölthető")
	adat.torol_mentes()
	for f2 in["proba.json", "proba.json.bak"]:
		DirAccess.remove_absolute(adat.mappa + f2)

func _cim_probak(adat: Node) -> void:
	print("Címek:")
	var regi_stat: Dictionary = adat.stat.duplicate()
	var regi_cim: int = adat.beall["cim"]
	adat.stat = adat.STAT_ALAP.duplicate()
	adat.stat["nyert"] = 4.0
	adat.beall["cim"] = -1
	_ok(adat.cim_nyitott() == 1 and adat.cim_index() == 0, "4 győzelem: az első cím")
	var a: = Szabaly.uj([{ "nev": "A" }, { "nev": "B" }], 30, 1, 1)
	a["nyertes"] = 0
	a["vege"] = true
	var uj: Array = adat.meccs_vege(a, 0)
	_ok(uj == [1], "az 5. győzelem megnyitja a második címet")
	adat.beall["cim"] = -2
	_ok(adat.cim_index() == -1, "„egyik sem” választható")
	adat.beall["cim"] = 4
	_ok(adat.cim_index() == 1, "meg nem szerzett cím nem rakható ki")
	_ok(adat.cim_ervenyes("x") == -1 and adat.cim_ervenyes(99) == -1 and adat.cim_ervenyes(2.0) == 2, "hálózati címsorszám ellenőrzése")
	adat.stat = regi_stat
	adat.beall["cim"] = regi_cim
	DirAccess.remove_absolute(adat.mappa + "statisztika.json")
	DirAccess.remove_absolute(adat.mappa + "statisztika.json.bak")
