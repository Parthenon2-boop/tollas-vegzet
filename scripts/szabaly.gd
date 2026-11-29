class_name Szabaly
const KARD: = 0
const VARAZS: = 1
const PAJZS: = 2
const VEDO: = 3
const ARANY1: = 4
const ARANY2: = 5
const ARANYELET: = 6
const URES: = 7          # üres mező: nem ér semmit, de letakarja, ami alatta van
const PAKLI_MERET: = 100
const MAX_SZELES: = 1000   # 1.4: nincs méretkorlát, a lapot mindig le lehet rakni (a tábla kicsinyít)
const MAX_JATEKOS: = 4
const ELET_MIN: = 10
const ELET_MAX: = 100
const ELET_ALAP: = 30
const ALAPLAP: = [[KARD, 1], [VARAZS, 1], [PAJZS, 1], [VEDO, 1]]
static var _pakli: Array = []
static func pakli() -> Array:
	if not _pakli.is_empty():
		return _pakli
	var r: = RandomNumberGenerator.new()
	r.seed = 20261129
	var kulon: Array = []
	for i in 6: kulon.append(ARANY2)
	for i in 6: kulon.append(ARANYELET)
	for i in 18: kulon.append(ARANY1)
	while kulon.size() < PAKLI_MERET: kulon.append(-1)
	var latott: = { }
	var n: = 0
	while _pakli.size() < PAKLI_MERET:
		var lap: Array = []
		for i in 4:
			var v: = r.randf()
			lap.append([r.randi_range(0, 3), 1 if v < 0.6 else 2])   # 3-as erő nincs (túl erős)
		var k: int = kulon[n]
		if k >= 0:
			lap[r.randi_range(0, 3)] = [k, 1]
		if n % 8 == 3:
			var hova: = r.randi_range(0, 3)
			if int(lap[hova][0]) <= VEDO:
				lap[hova] = [URES, 0]
		# egy lapon legfeljebb 2 azonos csirke lehet (3 már túl erős)
		var db: = [0, 0, 0, 0]
		for mezo in lap:
			if int(mezo[0]) <= VEDO:
				db[int(mezo[0])] += 1
		if db.max() > 2:
			continue
		var kulcsok: Array = []
		for f in 4: kulcsok.append(str(forgat(lap, f)))
		kulcsok.sort()
		if latott.has(kulcsok[0]):
			continue
		latott[kulcsok[0]] = true
		_pakli.append(lap)
		n += 1
	return _pakli
static func forgat(lap: Array, db: int) -> Array:
	var l: Array = lap.duplicate()
	for i in posmod(db, 4):
		l = [l[2], l[0], l[3], l[1]]
	return l
static func eltolas(i: int) -> Vector2i:
	return Vector2i(i % 2, i >> 1)
static func kulcs(v: Vector2i) -> String:
	return "%d,%d" % [v.x, v.y]
static func hely(k: String) -> Vector2i:
	var r: = k.split(",")
	return Vector2i(int(r[0]), int(r[1]))
static func hatarok(tabla: Dictionary) -> Rect2i:
	var a: = Vector2i(1000, 1000)
	var b: = Vector2i(-1000, -1000)
	for k in tabla:
		var v: = hely(k)
		a = Vector2i(mini(a.x, v.x), mini(a.y, v.y))
		b = Vector2i(maxi(b.x, v.x), maxi(b.y, v.y))
	return Rect2i(a, b - a + Vector2i.ONE)
static func lerakhato(tabla: Dictionary, p: Vector2i) -> bool:
	var fed: = false
	for i in 4:
		if tabla.has(kulcs(p + eltolas(i))):
			fed = true
	if not fed:
		return false
	var h: = hatarok(tabla)
	var a: = Vector2i(mini(h.position.x, p.x), mini(h.position.y, p.y))
	var b: = Vector2i(maxi(h.end.x, p.x + 2), maxi(h.end.y, p.y + 2))
	return b.x - a.x <= MAX_SZELES and b.y - a.y <= MAX_SZELES
static func helyek(tabla: Dictionary) -> Array:
	var h: = hatarok(tabla)
	var r: Array = []
	for y in range(h.position.y - 1, h.end.y):
		for x in range(h.position.x - 1, h.end.x):
			if lerakhato(tabla, Vector2i(x, y)):
				r.append(Vector2i(x, y))
	return r
static func ratesz(tabla: Dictionary, lap: Array, p: Vector2i) -> Dictionary:
	var t: = tabla.duplicate()
	for i in 4:
		t[kulcs(p + eltolas(i))] = [int(lap[i][0]), int(lap[i][1])]
	return t
static func ero(tabla: Dictionary) -> Array:
	var ossz: = [0, 0, 0, 0]
	var kesz: = { }
	for k in tabla:
		var f: = int(tabla[k][0])
		if f > VEDO or kesz.has(k):
			continue
		var sor: Array = [hely(k)]
		kesz[k] = true
		var db: = 0
		var s: = 0
		while not sor.is_empty():
			var v: Vector2i = sor.pop_back()
			db += 1
			s += int(tabla[kulcs(v)][1])
			for d in[Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var nk: = kulcs(v + d)
				if not kesz.has(nk) and tabla.has(nk) and int(tabla[nk][0]) == f:
					kesz[nk] = true
					sor.append(v + d)
		if db >= 2:
			ossz[f] += s
	return ossz
static func aranytermes(tabla: Dictionary) -> int:
	var n: = 0
	for k in tabla:
		match int(tabla[k][0]):
			ARANY1, ARANYELET: n += 1
			ARANY2: n += 2
	return n
static func elettoltok(tabla: Dictionary) -> int:
	var n: = 0
	for k in tabla:
		if int(tabla[k][0]) == ARANYELET:
			n += 1
	return n
static func sebzes(tam: Array, ved: Array) -> int:
	return maxi(0, int(tam[KARD]) - int(ved[PAJZS])) + maxi(0, int(tam[VARAZS]) - int(ved[VEDO]))
# kezdes: 0 = kockadobás (2 kocka, a legnagyobb kezd, holtversenynél az egyenlők újra dobnak),
# 1..4 = az adott hely kezd (ha nincs ilyen hely, kockadobás)
static func uj(jatekosok: Array, elet: int, toltes: int, mag: int, kezdes: = 0) -> Dictionary:
	elet = clampi(elet, ELET_MIN, ELET_MAX)
	var r: = RandomNumberGenerator.new()
	r.seed = mag
	var sor: Array = range(PAKLI_MERET)
	for i in range(sor.size() - 1, 0, -1):
		var j: = r.randi_range(0, i)
		var cs: int = sor[i]
		sor[i] = sor[j]
		sor[j] = cs
	var jk: Array = []
	for j in jatekosok:
		var tabla: = ratesz({ }, ALAPLAP, Vector2i.ZERO)
		jk.append({ "nev": str(j["nev"]), "gep": bool(j.get("gep", false)), "ikon": int(j.get("ikon", jk.size() % 4)), "elet": elet, "arany": 0,
			"tabla": tabla, "sebzett": 0, "lapok": 0, "aranyossz": 0, "toltott": 0, "legnagyobb": 0 })
	var a: = { "jatekosok": jk, "pakli": sor, "kinalat": [], "soron": 0, "kor": 1, "kezben": -1,
		"max_elet": elet, "toltes": toltes, "vege": false, "nyertes": -1, "ido": 0.0, "lepes": 0, "naplo": [] }
	for i in 3:
		a["kinalat"].append(int(a["pakli"].pop_back()))
	var dobasok: Array = []
	for j in jatekosok:
		dobasok.append([])
	var kezdo: = kezdes - 1
	if kezdo < 0 or kezdo >= jatekosok.size():
		var jeloltek: Array = range(jatekosok.size())
		while true:
			var legj: = 0
			for i in jeloltek:
				var d: = [r.randi_range(1, 6), r.randi_range(1, 6)]
				dobasok[i].append(d)
				legj = maxi(legj, d[0] + d[1])
			var maradt: Array = []
			for i in jeloltek:
				var d: Array = dobasok[i].back()
				if d[0] + d[1] == legj:
					maradt.append(i)
			jeloltek = maradt
			if jeloltek.size() == 1:
				break
		kezdo = int(jeloltek[0])
	a["soron"] = kezdo
	a["kezdo"] = kezdo
	a["dobasok"] = dobasok
	return a
static func ar(hely_i: int) -> int:
	return hely_i
static func huzhato(a: Dictionary, honnan: int) -> bool:
	if a["vege"] or int(a["kezben"]) >= 0:
		return false
	if honnan == -1:
		return not a["pakli"].is_empty()
	if honnan < 0 or honnan >= a["kinalat"].size():
		return false
	return int(a["jatekosok"][int(a["soron"])]["arany"]) >= ar(honnan)
static func huz(a: Dictionary, honnan: int) -> bool:
	if not huzhato(a, honnan):
		return false
	var j: Dictionary = a["jatekosok"][int(a["soron"])]
	if honnan == -1:
		a["kezben"] = int(a["pakli"].pop_back())
	else:
		j["arany"] = int(j["arany"]) - ar(honnan)
		a["kezben"] = int(a["kinalat"][honnan])
		a["kinalat"].remove_at(honnan)
		if not a["pakli"].is_empty():
			a["kinalat"].append(int(a["pakli"].pop_back()))
	a["lepes"] = int(a["lepes"]) + 1
	return true
static func lerak(a: Dictionary, p: Vector2i, forg: int) -> Dictionary:
	if a["vege"] or int(a["kezben"]) < 0:
		return { }
	var s: = int(a["soron"])
	var j: Dictionary = a["jatekosok"][s]
	if not lerakhato(j["tabla"], p):
		return { }
	var lap: = forgat(pakli()[int(a["kezben"])], forg)
	j["tabla"] = ratesz(j["tabla"], lap, p)
	a["kezben"] = -1
	j["lapok"] = int(j["lapok"]) + 1
	# 1.4: a táblán látható összes aranymező minden körödben fizet (nem fogy el)
	var arany: = aranytermes(j["tabla"])
	j["arany"] = int(j["arany"]) + arany
	j["aranyossz"] = int(j["aranyossz"]) + arany
	var tam: = ero(j["tabla"])
	var sebek: Array = []
	var ossz: = 0
	for i in a["jatekosok"].size():
		var e: Dictionary = a["jatekosok"][i]
		if i == s or int(e["elet"]) <= 0:
			continue
		var d: = mini(sebzes(tam, ero(e["tabla"])), int(e["elet"]))
		if d > 0:
			e["elet"] = int(e["elet"]) - d
			sebek.append([i, d])
			ossz += d
	j["sebzett"] = int(j["sebzett"]) + ossz
	j["legnagyobb"] = maxi(int(j["legnagyobb"]), ossz)
	var esemeny: = { "ki": s, "arany": arany, "sebek": sebek, "toltes": [] }
	a["lepes"] = int(a["lepes"]) + 1
	_tovabb(a, esemeny)
	return esemeny
static func elok(a: Dictionary) -> Array:
	var r: Array = []
	for i in a["jatekosok"].size():
		if int(a["jatekosok"][i]["elet"]) > 0:
			r.append(i)
	return r
static func _tovabb(a: Dictionary, esemeny: Dictionary) -> void:
	var el: = elok(a)
	if el.size() <= 1:
		a["vege"] = true
		a["nyertes"] = el[0] if el.size() == 1 else -1
		return
	var n: int = a["jatekosok"].size()
	var s: = int(a["soron"])
	var uj_s: = s
	var kezdo: = int(a.get("kezdo", 0))
	var uj_kor: = false
	for i in range(1, n + 1):
		uj_s = (s + i) % n
		if uj_s == kezdo:
			uj_kor = true
		if int(a["jatekosok"][uj_s]["elet"]) > 0:
			break
	a["soron"] = uj_s
	if uj_kor:
		a["kor"] = int(a["kor"]) + 1
		for i in el:
			var j: Dictionary = a["jatekosok"][i]
			var t: = mini(elettoltok(j["tabla"]) * int(a["toltes"]), int(a["max_elet"]) - int(j["elet"]))
			if t > 0:
				j["elet"] = int(j["elet"]) + t
				j["toltott"] = int(j["toltott"]) + t
				esemeny["toltes"].append([i, t])
	if a["pakli"].is_empty() and a["kinalat"].is_empty():
		a["vege"] = true
		var legj: = -1
		var hany: = 0
		for i in el:
			var e: = int(a["jatekosok"][i]["elet"])
			if legj < 0 or e > int(a["jatekosok"][legj]["elet"]):
				legj = i
				hany = 1
			elif e == int(a["jatekosok"][legj]["elet"]):
				hany += 1
		a["nyertes"] = legj if hany == 1 else -1
static func _ertek(a: Dictionary, s: int, tabla: Dictionary) -> float:
	var e: = ero(tabla)
	var v: = 0.0
	for i in a["jatekosok"].size():
		var o: Dictionary = a["jatekosok"][i]
		if i == s or int(o["elet"]) <= 0:
			continue
		var oe: = ero(o["tabla"])
		var d: = sebzes(e, oe)
		v += d * 2.0 + (100.0 if d >= int(o["elet"]) else 0.0)
		v -= sebzes(oe, e) * 1.5
	v += (e[0] + e[1]) * 0.6 + (e[2] + e[3]) * 0.4
	v += elettoltok(tabla) * int(a["toltes"]) * 2.0
	return v
# A gép erőssége: 0 könnyű, 1 közepes, 2 nehéz. A sáv azt adja meg, hogy a rangsorolt
# lépések legjobb mekkora részéből választ véletlenszerűen.
const GEP_SAV: = [0.6, 0.25, 0.0]
static func legjobb(a: Dictionary, lap_i: int, sav: = 0.0) -> Dictionary:
	var jeloltek: Array = []
	var s: = int(a["soron"])
	var tabla: Dictionary = a["jatekosok"][s]["tabla"]
	for f in 4:
		var lap: = forgat(pakli()[lap_i], f)
		for p in helyek(tabla):
			var uj: = ratesz(tabla, lap, p)
			var v: = _ertek(a, s, uj) + aranytermes(uj) * 1.2
			jeloltek.append({ "ertek": v, "p": p, "forg": f })
	jeloltek.sort_custom(func(x, y): return x["ertek"] > y["ertek"])
	return jeloltek[randi_range(0, int((jeloltek.size() - 1) * sav))]
static func gep_huzas(a: Dictionary, szint: = 2) -> int:
	# a könnyű gép mindig vakon húz a pakliból
	if szint == 0 and not a["pakli"].is_empty():
		return -1
	var legj: = -1
	var legv: = -1000000000.0
	for i in a["kinalat"].size():
		if not huzhato(a, i):
			continue
		var v: = float(legjobb(a, int(a["kinalat"][i]))["ertek"]) - ar(i) * 1.5
		if v > legv:
			legv = v
			legj = i
	var s: = int(a["soron"])
	var most: = _ertek(a, s, a["jatekosok"][s]["tabla"])
	if not a["pakli"].is_empty() and(legj < 0 or legv < most + 2.0):
		return -1
	return legj
