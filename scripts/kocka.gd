class_name Kocka
extends Control
## Egy dobókocka rajza (a beépített betűben nincs kockajel, ezért pöttyökkel rajzoljuk).

const PONTOK: = {
	1: [Vector2(0.5, 0.5)],
	2: [Vector2(0.27, 0.27), Vector2(0.73, 0.73)],
	3: [Vector2(0.27, 0.27), Vector2(0.5, 0.5), Vector2(0.73, 0.73)],
	4: [Vector2(0.27, 0.27), Vector2(0.73, 0.27), Vector2(0.27, 0.73), Vector2(0.73, 0.73)],
	5: [Vector2(0.27, 0.27), Vector2(0.73, 0.27), Vector2(0.5, 0.5), Vector2(0.27, 0.73), Vector2(0.73, 0.73)],
	6: [Vector2(0.27, 0.25), Vector2(0.73, 0.25), Vector2(0.27, 0.5), Vector2(0.73, 0.5), Vector2(0.27, 0.75), Vector2(0.73, 0.75)],
}

var ertek: = 1:
	set(v):
		ertek = clampi(v, 1, 6)
		queue_redraw()


func _init(meret: = 44.0) -> void:
	custom_minimum_size = Vector2(meret, meret)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r: = Rect2(Vector2.ZERO, size)
	Rajz.doboz(self, r, Color("f6ecd6"), Color("3a210f"), 2, size.x * 0.18)
	for p in PONTOK[ertek]:
		draw_circle(p * size, size.x * 0.09, Color("2a1608"), true, -1.0, true)
