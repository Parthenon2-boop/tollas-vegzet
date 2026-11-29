class_name LapGomb
extends Control
signal kattintas
var mezok: Array = []
var aktiv: = false
var _rajta: = false
func _init(meret: = 92.0) -> void:
	custom_minimum_size = Vector2(meret, meret)
	size = custom_minimum_size
	mouse_entered.connect(func(): _rajta = true ; queue_redraw())
	mouse_exited.connect(func(): _rajta = false ; queue_redraw())
func _gui_input(e: InputEvent) -> void:
	if aktiv and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		kattintas.emit()
func _draw() -> void:
	var r: = Rect2(Vector2.ZERO, size)
	if aktiv:
		Rajz.doboz(self, r.grow(8), Color(1.0, 0.85, 0.3, 0.75 if _rajta else 0.35), Color(0, 0, 0, 0), 0, 14)
	if mezok.is_empty():
		Rajz.hatlap(self, r)
	else:
		Rajz.lap(self, r, mezok)
