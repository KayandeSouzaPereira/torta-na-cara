extends Tela

var opcao_suspeito: OptionButton
var opcoes: Dictionary = {}  # categoria -> OptionButton
var botao_acusar: Button
var botao_confirmar: Button
var botao_voltar: Button
var confirmacao: Label


func montar() -> void:
	var coluna := folha_na_mesa(Folha.Tipo.FICHA, 680)
	Estilo.datilografar(rotulo(coluna, "Ficha de acusação"))
	rotulo(coluna, "Quem matou?")
	opcao_suspeito = _lista(coluna)
	for s: Dictionary in partida.motor.dados()["suspeitos"]:
		_item(opcao_suspeito, s["nome"], s["id"])
	for categoria: String in partida.motor.dados()["acusacao"]["categorias"]:
		rotulo(coluna, "Prova de %s" % categoria)
		opcoes[categoria] = _lista(coluna)
	botao_acusar = botao(coluna, "Acusar", pedir_confirmacao)
	confirmacao = rotulo(coluna, "Só há uma tentativa. Tem certeza?")
	botao_confirmar = botao(coluna, "Confirmar acusação", confirmar)
	botao_voltar = botao(coluna, "Voltar", func() -> void: ir.emit("salao"))
	atualizar()


func atualizar() -> void:
	for categoria: String in opcoes:
		var lista: OptionButton = opcoes[categoria]
		lista.clear()
		_item(lista, "(nada)", "")
		for id in partida.motor.provas():
			_item(lista, partida.motor.prova(id)["nome"], id)
	confirmacao.visible = false
	botao_confirmar.visible = false
	botao_voltar.text = "Voltar"


func pedir_confirmacao() -> void:
	confirmacao.visible = true
	botao_confirmar.visible = true


func confirmar() -> void:
	var provas := {}
	for categoria: String in opcoes:
		provas[categoria] = escolhido(opcoes[categoria])
	var final := partida.acusar(escolhido(opcao_suspeito), provas)
	if not final.is_empty():
		ir.emit("final:" + final)


static func escolhido(lista: OptionButton) -> String:
	return lista.get_item_metadata(lista.selected)


func _lista(pai: Control) -> OptionButton:
	var lista := OptionButton.new()
	lista.item_selected.connect(func(_i: int) -> void:
		confirmacao.visible = false
		botao_confirmar.visible = false)
	pai.add_child(lista)
	return lista


func _item(lista: OptionButton, texto: String, id: String) -> void:
	lista.add_item(texto)
	lista.set_item_metadata(lista.item_count - 1, id)
