class_name Repulo
extends Control
var mezok: Array = []
var kep: Texture2D = null
var targy: = ""        # dobott tárgy (Rajz.targy), ha nem lap
var loccs: = false      # a tárgy becsapódása (Rajz.loccs)
var lebeg: = false
var _t: = 0.0
var _forgatas: Tween
func _init(meret: float, lap_mezok: Array = []) -> void:
	size = Vector2(meret, meret)
	pivot_offset = size / 2.0
	mezok = lap_mezok
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 15
func kozep() -> Vector2:
	return position + size / 2.0
func repul(cel: Vector2, ido: float, meretre: = -1.0, iv: = 90.0, szog: = 0.0) -> Tween:
	var honnan: = kozep()
	var felezo: = (honnan + cel) / 2.0 + Vector2(randf_range(-30, 30), - iv)
	var s0: = scale.x
	var s1: = s0 if meretre < 0.0 else meretre / size.x
	var r0: = rotation
	var billen: = randf_range(-0.22, 0.22)
	var tw: = create_tween()
	tw.tween_method(func(u: float):
		var p: = honnan.lerp(felezo, u).lerp(felezo.lerp(cel, u), u)
		position = p - size / 2.0
		scale = Vector2.ONE * (lerpf(s0, s1, u) + sin(u * PI) * 0.12)
		rotation = lerpf(r0, szog, u) + sin(u * PI) * billen, 0.0, 1.0, ido).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tw
func fordit(uj_mezok: Array) -> void:
	mezok = uj_mezok
	if _forgatas:
		_forgatas.kill()
	rotation = - PI / 2.0
	_forgatas = create_tween()
	_forgatas.tween_property(self, "rotation", 0.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	queue_redraw()
func _process(delta: float) -> void:
	if lebeg:
		_t += delta
		position.y += sin(_t * 2.6) * delta * 9.0
		if _forgatas == null or not _forgatas.is_running():
			rotation = sin(_t * 1.7) * 0.07
func _draw() -> void:
	var r: = Rect2(Vector2.ZERO, size)
	if kep:
		draw_texture_rect(kep, r, false)
		return
	if targy != "":
		if loccs:
			Rajz.loccs(self, r, targy)
		else:
			Rajz.targy(self, r, targy)
		return
	Rajz.doboz(self, Rect2(r.position + Vector2(5, 9), r.size), Color(0, 0, 0, 0.32), Color(0, 0, 0, 0), 0, 12)
	if mezok.is_empty():
		Rajz.hatlap(self, r)
	else:
		Rajz.lap(self, r, mezok)
