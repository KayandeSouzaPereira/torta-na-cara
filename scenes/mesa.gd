class_name Mesa
extends Control
## Tampo de madeira atrás das folhas.


func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.30, 0.17, 0.10))
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7  # sempre os mesmos veios
	var y := 0.0
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.16, 0.08, 0.05), 3.0)
		for i in 9:
			var x := sorteio.randf_range(0, size.x)
			var veio := y + sorteio.randf_range(10, 80)
			draw_line(Vector2(x, veio), Vector2(x + sorteio.randf_range(60, 260), veio),
				Color(0.38, 0.23, 0.13, 0.6), 2.0)
		y += 92.0
