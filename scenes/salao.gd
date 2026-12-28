extends Tela
## Versão em texto: um botão por ponto. Os pontos clicáveis em 3D são da T08.

var botoes_ponto: Dictionary = {}  # id da prova -> Button
var botao_interrogar: Button
var botao_titulo: Button
var achado: Label


func montar() -> void:
	var coluna := coluna_com_margem()
	rotulo(coluna, "Salão")
	var fatos: Array = partida.motor.dados()["fatos_publicos"]
	rotulo(coluna, "\n".join(PackedStringArray(fatos)))
	var numero := 1
	for prova: Dictionary in partida.motor.dados()["provas"]:
		if not prova["inicial"]:
			continue
		var id: String = prova["id"]
		botoes_ponto[id] = botao(coluna, "Examinar o ponto %d" % numero, examinar.bind(id))
		numero += 1
	achado = rotulo(coluna)
	botao_interrogar = botao(coluna, "Interrogar", func() -> void: ir.emit("interrogatorio"))
	botao_titulo = botao(coluna, "Voltar ao título (abandona a partida)",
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
