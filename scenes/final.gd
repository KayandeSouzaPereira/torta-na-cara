extends Tela

var resultado: String = ""
var titulo: Label
var botao_de_novo: Button


func montar() -> void:
	var coluna := folha_na_mesa(Folha.Tipo.FICHA, 720)
	coluna.add_theme_constant_override("separation", 20)
	var final: Dictionary = partida.motor.dados()["acusacao"]["finais"][resultado]
	Estilo.datilografar(rotulo(coluna, "Relatório do inspetor"), 20)
	titulo = Estilo.datilografar(rotulo(coluna, final["titulo"]), 36)
	rotulo(coluna, final["texto"])
	var carimbo := Control.new()
	carimbo.custom_minimum_size.y = 90
	carimbo.draw.connect(func() -> void: Estilo.carimbar(
		carimbo, "CASO ENCERRADO", Vector2(carimbo.size.x * 0.7, 50), 30))
	coluna.add_child(carimbo)
	botao_de_novo = botao(coluna, "Jogar de novo", func() -> void: ir.emit("jogar"))
	botao(coluna, "Voltar ao título", func() -> void: ir.emit("titulo"))
