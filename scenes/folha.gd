class_name Folha
extends PanelContainer
## Fundo de papel desenhado: ficha, bloco de notas com espiral ou pasta.

enum Tipo { FICHA, BLOCO, PASTA }

var tipo: Tipo


func _init(p_tipo: Tipo = Tipo.FICHA) -> void:
	tipo = p_tipo
	var margens := StyleBoxEmpty.new()
	margens.content_margin_left = 40 if tipo == Tipo.BLOCO else 14
	margens.content_margin_right = 14
	margens.content_margin_top = 12 if tipo == Tipo.BLOCO else 18
	margens.content_margin_bottom = 10
	add_theme_stylebox_override("panel", margens)
	resized.connect(queue_redraw)


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	draw_rect(Rect2(Vector2(5, 6), size), Color(0, 0, 0, 0.35))
	match tipo:
		Tipo.PASTA:
			draw_rect(Rect2(14, -10, 130, 14), Estilo.PASTA)  # orelha da pasta
			draw_rect(area, Estilo.PASTA)
			draw_rect(area.grow(-5), Color(0, 0, 0, 0.12), false, 1.0)
		Tipo.FICHA:
			draw_rect(area, Estilo.PAPEL)
			draw_line(Vector2(0, 8), Vector2(size.x, 8), Color(Estilo.VERMELHO, 0.7), 2.0)
		Tipo.BLOCO:
			draw_rect(area, Estilo.PAPEL)
			draw_line(Vector2(32, 0), Vector2(32, size.y), Color(Estilo.VERMELHO, 0.55), 2.0)
			var y := 18.0
			while y < size.y - 10:
				draw_circle(Vector2(12, y), 5.0, Color(0.10, 0.07, 0.08))
				draw_arc(Vector2(6, y), 8.0, PI * 0.6, PI * 1.9, 10, Color(0.6, 0.6, 0.64), 3.0)
				y += 30.0
