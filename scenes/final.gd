extends Tela

var resultado: String = ""
var titulo: Label
var botao_de_novo: Button


func montar() -> void:
	var coluna := coluna_com_margem(96)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	var final: Dictionary = partida.motor.dados()["acusacao"]["finais"][resultado]
	titulo = rotulo(coluna, final["titulo"])
	titulo.add_theme_font_size_override("font_size", 40)
	rotulo(coluna, final["texto"])
	botao_de_novo = botao(coluna, "Jogar de novo", func() -> void: ir.emit("jogar"))
	botao(coluna, "Voltar ao título", func() -> void: ir.emit("titulo"))
