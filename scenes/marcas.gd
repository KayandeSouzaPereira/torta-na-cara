class_name Marcas
extends Control
## Quadradinhos de um contador: cheios são o que resta, riscados o que se gastou.

var valor: int = 0
var maximo: int = 0


func _init() -> void:
	size_flags_vertical = SIZE_SHRINK_CENTER


func definir(p_valor: int, p_maximo: int) -> void:
	valor = p_valor
	maximo = p_maximo
	custom_minimum_size = Vector2(maximo * 17, 16)
	queue_redraw()


func _draw() -> void:
	for i in maximo:
		var caixa := Rect2(i * 17, 1, 13, 13)
		if i < valor:
			draw_rect(caixa, Estilo.TINTA)
		else:
			draw_rect(caixa.grow(-1), Estilo.TINTA_FRACA, false, 2.0)
			draw_line(caixa.position, caixa.end, Estilo.VERMELHO, 2.0)
