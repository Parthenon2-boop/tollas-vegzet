extends Node
var _zene: = AudioStreamPlayer.new()
var _csatornak: Array[AudioStreamPlayer] = []
var _kov: = 0
var _tar: = { }
func _ready() -> void:
	add_child(_zene)
	for i in 10:
		var p: = AudioStreamPlayer.new()
		add_child(p)
		_csatornak.append(p)
	for n in["kot1", "kot2", "kot3", "kukorek", "utes", "lap", "erme", "kard", "varazs", "pajzs", "bura"]:
		_tar[n] = load("res://audio/%s.wav" % n)
	for al in ["mosomedve", "macska", "kutya"]:
		for n in ["kot1", "kot2", "kot3", "kukorek"]:
			_tar[al + "_" + n] = load("res://audio/%s_%s.wav" % [al, n])
	_tar["csengo"] = _csengo()
	_zene.stream = load("res://audio/zene.wav")
	_zene.finished.connect(_zene.play)
	hangero()
	_zene.play()
func hangero() -> void:
	var z: = float(Adat.beall["zene"])
	_zene.volume_db = linear_to_db(maxf(z * 0.8, 0.0001))
func szol(nev: String, magassag: = 1.0, kesleltet: = 0.0) -> void:
	var v: = float(Adat.beall["hang"])
	# az állathang (kotkodács, kukorékolás) a játszott állattól függ
	if nev.begins_with("kot") or nev == "kukorek":
		if Rajz.allat != "csirke" and _tar.has(Rajz.allat + "_" + nev):
			nev = Rajz.allat + "_" + nev
	if v <= 0.0 or not _tar.has(nev):
		return
	if kesleltet > 0.0:
		await get_tree().create_timer(kesleltet).timeout
	var p: = _csatornak[_kov]
	_kov = (_kov + 1) % _csatornak.size()
	p.stream = _tar[nev]
	p.pitch_scale = magassag
	p.volume_db = linear_to_db(v) + (6.0 if nev == "csengo" else 0.0)   # a „te jössz” csengő hangosabb
	p.play()
## Az állat rövid hangja (csirke: kotkodács, macska: nyávogás, kutya: vau, mosómedve: csacsogás)
func csirke(kesleltet: = 0.0) -> void:
	szol("kot%d" % randi_range(1, 3), randf_range(0.85, 1.2), kesleltet)
## Csilingelés (amikor én jövök): két csengőhang, programból előállítva
func _csengo() -> AudioStreamWAV:
	var rate: = 44100
	var hossz: = int(rate * 1.1)
	var adat: = PackedByteArray()
	adat.resize(hossz * 2)
	var hangok: = [[1318.5, 0.0], [1760.0, 0.13]]
	for n in hossz:
		var t: = float(n) / rate
		var v: = 0.0
		for h in hangok:
			var tt: float = t - h[1]
			if tt >= 0.0:
				var f: float = h[0]
				var burok: = exp(-tt * 5.0) * minf(tt * 400.0, 1.0)
				v += burok * (sin(TAU * f * tt) + 0.35 * sin(TAU * f * 2.76 * tt) * exp(-tt * 9.0) + 0.15 * sin(TAU * f * 5.4 * tt) * exp(-tt * 14.0))
		adat.encode_s16(n * 2, int(clampf(v * 0.75, -1.0, 1.0) * 32767.0))
	var w: = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = adat
	return w
