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
	_zene.stream = load("res://audio/zene.wav")
	_zene.finished.connect(_zene.play)
	hangero()
	_zene.play()
func hangero() -> void:
	var z: = float(Adat.beall["zene"])
	_zene.volume_db = linear_to_db(maxf(z * 0.8, 0.0001))
func szol(nev: String, magassag: = 1.0, kesleltet: = 0.0) -> void:
	var v: = float(Adat.beall["hang"])
	if v <= 0.0 or not _tar.has(nev):
		return
	if kesleltet > 0.0:
		await get_tree().create_timer(kesleltet).timeout
	var p: = _csatornak[_kov]
	_kov = (_kov + 1) % _csatornak.size()
	p.stream = _tar[nev]
	p.pitch_scale = magassag
	p.volume_db = linear_to_db(v)
	p.play()
func csirke(kesleltet: = 0.0) -> void:
	szol("kot%d" % randi_range(1, 3), randf_range(0.85, 1.2), kesleltet)
