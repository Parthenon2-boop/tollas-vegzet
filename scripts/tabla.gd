class_name Tabla
extends Control
signal lerakas(p: Vector2i)
signal szellem_valtozott
signal forgatas
var tabla: Dictionary = { }
var kezben: Array = []
var szellem: Variant = null
var max_mezo: = 58.0
var erintos: = false
var takaras: Variant = null
var segit: = true          # kombók kiemelése (összekötő pöttyök, halványított magányos csirkék)
var _cella: = 40.0
var _origo: = Vector2.ZERO
func beallit(uj_tabla: Dictionary, lap: Array) -> void:
	tabla = uj_tabla
	kezben = lap
	if kezben.is_empty():
		szellem = null
	_meretez()
	queue_redraw()
func _meretez() -> void:
	if tabla.is_empty():
		return
	var h: = Szabaly.hatarok(tabla)
	if not kezben.is_empty():
		h = h.grow(1)
	_cella = minf(max_mezo, minf(size.x / h.size.x, size.y / h.size.y))
	_origo = size / 2.0 - (Vector2(h.position) + Vector2(h.size) / 2.0) * _cella
func _notification(mi: int) -> void:
	if mi == NOTIFICATION_RESIZED:
		_meretez()
		queue_redraw()
func _pont(egyseg: Vector2) -> Vector2i:
	var g: = (egyseg - _origo) / _cella
	return Vector2i(roundi(g.x) - 1, roundi(g.y) - 1)
func _gui_input(e: InputEvent) -> void:
	if kezben.is_empty():
		return
	if e is InputEventMouseMotion and not erintos:
		_szellem_ide(_pont(e.position))
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			var p: = _pont(e.position)
			var megerositve: bool = not erintos or(szellem != null and szellem == p)
			_szellem_ide(p)
			if megerositve and Szabaly.lerakhato(tabla, p):
				lerakas.emit(p)
		elif e.button_index in[MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			accept_event()
			forgatas.emit()
func _szellem_ide(p: Vector2i) -> void:
	if szellem != null and szellem == p:
		return
	szellem = p
	queue_redraw()
	szellem_valtozott.emit()
func mezo_hely(v: Vector2i) -> Rect2:
	return _hol(v)
func _hol(v: Vector2i) -> Rect2:
	return Rect2(_origo + Vector2(v) * _cella, Vector2(_cella, _cella))
func _draw() -> void:
	if tabla.is_empty():
		return
	if takaras != null:
		for k in takaras:
			Rajz.doboz(self, _hol(Szabaly.hely(k)).grow(4), Color(0.96, 0.9, 0.76), Color(0, 0, 0, 0), 0, 8)
		for k in takaras:
			Rajz.mezo(self, _hol(Szabaly.hely(k)), takaras[k])
		return
	var lathato: = tabla
	if szellem != null and not kezben.is_empty() and Szabaly.lerakhato(tabla, szellem):
		lathato = Szabaly.ratesz(tabla, kezben, szellem)
	for k in tabla:
		Rajz.doboz(self, _hol(Szabaly.hely(k)).grow(4), Color(0.96, 0.9, 0.76), Color(0, 0, 0, 0), 0, 8)
	for k in tabla:
		Rajz.mezo(self, _hol(Szabaly.hely(k)), tabla[k])
	if szellem != null and not kezben.is_empty():
		var jo: = Szabaly.lerakhato(tabla, szellem)
		var r: = Rect2(_hol(szellem).position, Vector2(_cella, _cella) * 2)
		Rajz.lap(self, r, kezben, 1.0 if jo else 0.45)
		Rajz.doboz(self, r.grow(5), Color(0, 0, 0, 0), Color("7dff6a") if jo else Color("ff4b3a"), 3, 10)
	if not segit:
		return
	for k in lathato:
		var v: = Szabaly.hely(k)
		var f: = int(lathato[k][0])
		if f > 3:
			continue
		# a magányos csirke nem számít: halványítva jelöljük
		var tarsa: = false
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var szomszed: = Szabaly.kulcs(v + d)
			if lathato.has(szomszed) and int(lathato[szomszed][0]) == f:
				tarsa = true
		if not tarsa:
			Rajz.doboz(self, _hol(v).grow(-1), Color(0.05, 0.03, 0.02, 0.5), Color(0, 0, 0, 0), 0, _cella * 0.12)
		for d in[Vector2i.RIGHT, Vector2i.DOWN]:
			var nk: = Szabaly.kulcs(v + d)
			if lathato.has(nk) and int(lathato[nk][0]) == f:
				var a: = _hol(v).get_center()
				var b: = _hol(v + d).get_center()
				var kozep: = (a + b) / 2.0
				draw_circle(kozep, _cella * 0.13, Color(0.08, 0.05, 0.03), true, -1.0, true)
				draw_circle(kozep, _cella * 0.09, Color("ffe27a"), true, -1.0, true)
