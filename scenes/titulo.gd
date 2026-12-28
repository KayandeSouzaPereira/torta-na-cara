extends Tela

var botao_jogar: Button
var botao_configurar: Button
var modo: Label


func montar() -> void:
	var coluna := coluna_com_margem(160)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	rotulo(coluna, partida.motor.dados()["titulo"]).add_theme_font_size_override("font_size", 48)
	modo = rotulo(coluna)
	botao_jogar = botao(coluna, "Jogar", func() -> void: ir.emit("jogar"))
	botao_configurar = botao(coluna, "Configurar IA", func() -> void: ir.emit("configuracao"))
	botao(coluna, "Sair", func() -> void: get_tree().quit())
	atualizar()


func atualizar() -> void:
	var config := partida.config
	modo.text = "Modo: sem IA" if config.sem_ia or config.modelo.is_empty() \
		else "Modo: com IA (%s)" % config.modelo
