extends Tela
## Versão em texto: um botão por ponto. Os pontos clicáveis em 3D são da T08.

var botoes_ponto: Dictionary = {}  # id da prova -> Button
var botao_interrogar: Button
var botao_titulo: Button
var achado: Label


func montar() -> void:
	add_child(Mesa.new())
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 24)
	coluna_com_margem(28).add_child(colunas)
	colunas.size_flags_vertical = SIZE_EXPAND_FILL

	var bloco := Folha.new(Folha.Tipo.BLOCO)
	bloco.size_flags_horizontal = SIZE_EXPAND_FILL
	colunas.add_child(bloco)
	var notas := VBoxContainer.new()
	notas.add_theme_constant_override("separation", 14)
	bloco.add_child(notas)
	Estilo.datilografar(rotulo(notas, "Salão"))
	for fato: String in partida.motor.dados()["fatos_publicos"]:
		rotulo(notas, "- " + fato)
	notas.add_child(HSeparator.new())
	achado = rotulo(notas)

	var pasta := Folha.new(Folha.Tipo.PASTA)
	pasta.custom_minimum_size.x = 390
	colunas.add_child(pasta)
	var fichas := VBoxContainer.new()
	fichas.add_theme_constant_override("separation", 16)
	pasta.add_child(fichas)
	Estilo.datilografar(rotulo(fichas, "Evidências"))
	var numero := 1
	for prova: Dictionary in partida.motor.dados()["provas"]:
		if not prova["inicial"]:
			continue
		var id: String = prova["id"]
		botoes_ponto[id] = botao(fichas, "Examinar o ponto %d" % numero, examinar.bind(id))
		numero += 1
	var vao := Control.new()
	vao.size_flags_vertical = SIZE_EXPAND_FILL
	fichas.add_child(vao)
	botao_interrogar = botao(fichas, "Interrogar", func() -> void: ir.emit("interrogatorio"))
	botao_titulo = botao(fichas, "Voltar ao título (abandona a partida)",
		func() -> void: ir.emit("titulo"))
	atualizar()


func examinar(id: String) -> void:
	partida.coletar_prova(id)
	var prova := partida.motor.prova(id)
	botoes_ponto[id].text = "✔ " + prova["nome"]
	achado.text = "%s: %s" % [prova["nome"], prova["descricao"]]
	atualizar()


func atualizar() -> void:
	botao_interrogar.visible = partida.motor.provas_iniciais_coletadas()
