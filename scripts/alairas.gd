class_name Alairas
## Online lépések hitelesítése.
## A szoba minden üzenete a Supabase-továbbítón át MINDENKIHEZ eljut, ezért titkot nem lehet „csak a gazdának”
## elküldeni. Helyette minden vendégnek saját RSA-kulcspárja van (egyszer készül, user://-ban marad, így
## újracsatlakozáskor ugyanaz). A belépéskor a NYILVÁNOS kulcsot küldi, a játékos-azonosító ennek a lenyomata
## (azon = sha256(nyilvános kulcs) eleje) – ezt bárki láthatja, hamisítani nem lehet vele.
## A lépéseket és a figuraváltást a vendég a titkos kulccsal aláírja (szobakód + azon + sorszám + tartalom),
## a gazda a belépéskor eltett nyilvános kulccsal ellenőrzi; a sorszámnak nőnie kell (nincs visszajátszás).
const BITEK: = 2048
static var fajl: = "user://jatekos_kulcs.key"
static var _kulcs: CryptoKey = null
static var _azon: = ""
static var _utolso_sorszam: = 0
static var _crypto: = Crypto.new()

## A saját kulcspár (első hívásra betölti, ha nincs: elkészíti és elmenti)
static func kulcs() -> CryptoKey:
	if _kulcs != null:
		return _kulcs
	var k: = CryptoKey.new()
	if not (FileAccess.file_exists(fajl) and k.load(fajl) == OK):
		k = _crypto.generate_rsa(BITEK)
		if k == null:
			return null
		k.save(fajl)
	_kulcs = k
	_azon = lenyomat(k.save_to_string(true))
	return _kulcs
## Más kulcsfájl (pl. két helyi próbapéldány): a következő hívás azt tölti be
static func fajlt_valt(uj: String) -> void:
	fajl = uj
	_kulcs = null
	_azon = ""
static func nyilvanos() -> String:
	return kulcs().save_to_string(true) if kulcs() != null else ""
static func azon() -> String:
	kulcs()
	return _azon
static func lenyomat(nyilvanos_pem: String) -> String:
	return nyilvanos_pem.strip_edges().sha256_text().left(32)

## Az aláírt szöveg: csak a megadott mezők, egész számként (a JSON-továbbítás a számokat lebegőpontossá,
## a kulcsok sorrendjét pedig bármivé teheti, ezért nem a nyers üzenetet írjuk alá)
const MEZOK: = { "lep": ["act", "h", "x", "y", "f"], "ikon": ["ikon"], "be": ["v", "nev", "ikon", "cim"], "el": [] }
static func alairando(szobakod: String, m: Dictionary) -> String:
	var t: = str(m.get("t", ""))
	var n: Variant = m.get("n", 0)
	var reszek: = [szobakod, t, str(m.get("azon", "")), str(int(n)) if (n is int or n is float) else "?"]
	for k in MEZOK.get(t, []):
		var v: Variant = m.get(k, 0)
		reszek.append(str(int(v)) if (v is int or v is float) else JSON.stringify(str(v)))
	return "|".join(reszek)
## Kiegészíti az üzenetet azonosítóval, sorszámmal és aláírással
static func alair(szobakod: String, m: Dictionary) -> Dictionary:
	if kulcs() == null:
		return m
	_utolso_sorszam = maxi(_utolso_sorszam + 1, int(Time.get_unix_time_from_system() * 1000.0))
	m["azon"] = azon()
	m["n"] = _utolso_sorszam
	var al: = _crypto.sign(HashingContext.HASH_SHA256, alairando(szobakod, m).sha256_buffer(), kulcs())
	m["al"] = Marshalls.raw_to_base64(al)
	return m

## Igaz, ha a nyilvános kulcs tényleg ehhez az azonosítóhoz tartozik (belépéskor)
static func kulcs_jo(azonosito: String, nyilvanos_pem: String) -> bool:
	if azonosito == "" or nyilvanos_pem.length() > 4096 or lenyomat(nyilvanos_pem) != azonosito:
		return false
	var k: = CryptoKey.new()
	return k.load_from_string(nyilvanos_pem, true) == OK
## A gazda oldalán: a hely (helyek[i]) gazdájától jött-e az üzenet. Siker esetén a sorszámot eltárolja.
static func ellenoriz(szobakod: String, hely: Dictionary, m: Dictionary) -> bool:
	var pem: = str(hely.get("kulcs", ""))
	if pem == "" or str(m.get("azon", "")) != str(hely.get("azon", "")) or lenyomat(pem) != str(hely.get("azon", "")):
		return false
	var n: Variant = m.get("n")
	if not (n is int or n is float) or int(n) <= int(hely.get("n", 0)):
		return false
	var al_b64: Variant = m.get("al")
	if not al_b64 is String or al_b64.length() > 2048:
		return false
	var al: = Marshalls.base64_to_raw(al_b64)
	if al.is_empty():
		return false
	var k: = CryptoKey.new()
	if k.load_from_string(pem, true) != OK:
		return false
	if not _crypto.verify(HashingContext.HASH_SHA256, alairando(szobakod, m).sha256_buffer(), al, k):
		return false
	hely["n"] = int(n)
	return true
