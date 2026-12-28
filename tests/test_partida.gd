extends TesteBase
## Joga pela interface, do título ao final, com o ProvedorFalso.

const PartidaJogo := preload("res://src/partida.gd")


## Só responde quando o teste mandar.
class ProvedorLento extends ProvedorIA:
	signal liberar

	func gerar(_mensagens: Array[Dictionary]) -> ProvedorIA.Retorno:
		await liberar
		var r := ProvedorIA.Retorno.new()
		r.texto = "{\"fala\": \"Resposta atrasada.\"}"
		return r


func _jogo() -> Array:
	var partida: PartidaJogo = PartidaJogo.new()
	partida.config = Config.new("user://teste_partida.cfg")
	arvore.root.add_child(partida)
	var tela: Control = load("res://scenes/principal.tscn").instantiate()
	tela.partida = partida
	arvore.root.add_child(tela)
	return [partida, tela]


func _fim(jogo: Array) -> void:
	jogo[1].free()
	jogo[0].free()


func _apertar(b: Button) -> void:
	verificar(b.is_visible_in_tree() and not b.disabled, "botão indisponível: " + b.text)
	if b.toggle_mode:
		b.button_pressed = true
	else:
		b.pressed.emit()


func _ate_o_interrogatorio(tela: Control) -> Control:
	_apertar(tela.atual.botao_jogar)
	verificar(not tela.atual.botao_interrogar.visible, "interrogar antes das provas")
	for botao: Button in tela.atual.botoes_ponto.values():
		_apertar(botao)
	_apertar(tela.atual.botao_interrogar)
	return tela.atual


func _confrontar(sala: Control, depoimento: String, prova: String) -> void:
	sala.caderno.abas.current_tab = 0
	_apertar(sala.caderno.botoes_depoimento[depoimento])
	sala.caderno.abas.current_tab = 1
	_apertar(sala.caderno.botoes_prova[prova])
	_apertar(sala.caderno.botao_confrontar)


func _perguntar(sala: Control, texto: String) -> void:
	sala.campo.text = texto
	_apertar(sala.botao_perguntar)


func _acusar(tela: Control, suspeito: int, provas: Dictionary) -> void:
	_apertar(tela.atual.botao_acusar)
	var acusacao: Control = tela.atual
	acusacao.opcao_suspeito.select(suspeito)
	for categoria: String in provas:
		var lista: OptionButton = acusacao.opcoes[categoria]
		for i in lista.item_count:
			if lista.get_item_metadata(i) == provas[categoria]:
				lista.select(i)
	_apertar(acusacao.botao_acusar)
	_apertar(acusacao.botao_confirmar)


func test_partida_perfeita_pela_interface() -> void:
	var jogo := _jogo()
	var tela: Control = jogo[1]
	var sala := _ate_o_interrogatorio(tela)
	_confrontar(sala, "D1", "bigode_batom")
	_perguntar(sala, "Que horas são?")
	verificar(sala.conversa.get_parsed_text().contains("maquiagem"), "sem reserva na tela")
	_apertar(sala.botoes_suspeito["soluco"])
	_confrontar(sala, "D3", "garfo_prata")
	_apertar(sala.botoes_suspeito["banha"])
	_confrontar(sala, "D5", "luva_chantilly")
	_perguntar(sala, "como foi o almoço?")
	_confrontar(sala, "D8", "ketchup_monogramado")
	_perguntar(sala, "e a torta?")
	_confrontar(sala, "D6", "torta_gelada")
	_confrontar(sala, "D7", "etiqueta_freezer")
	_acusar(tela, 2, {"arma": "etiqueta_freezer", "oportunidade": "luva_chantilly",
		"motivo": "caderno_chef"})
	igual(tela.atual.titulo.text, "Justiça servida gelada", "final")
	_apertar(tela.atual.botao_de_novo)
	igual(jogo[0].motor.provas().size(), 0, "partida não reiniciou")
	_fim(jogo)


func test_credibilidade_zerada_trava_e_leva_a_acusacao() -> void:  # INT-15
	var jogo := _jogo()
	var tela: Control = jogo[1]
	var sala := _ate_o_interrogatorio(tela)
	for prova in ["torta_gelada", "laudo_galo", "garfo_prata", "ketchup_monogramado"]:
		_confrontar(sala, "D1", prova)
	verificar(sala.caderno.botao_confrontar.disabled, "par repetível")  # INT-13
	_perguntar(sala, "almoço")
	_confrontar(sala, "D2", "torta_gelada")
	verificar(not sala.campo.editable, "ainda pergunta")
	verificar(sala.botoes_suspeito["soluco"].disabled, "ainda troca")
	igual(sala.situacao.text, sala.DELEGADO, "aviso do delegado")
	_acusar(tela, 1, {})
	igual(tela.atual.titulo.text, "Torta de climão", "final")
	_fim(jogo)


func test_resposta_pendente_bloqueia_a_tela() -> void:  # INT-07
	var jogo := _jogo()
	var sala := _ate_o_interrogatorio(jogo[1])
	var lento := ProvedorLento.new()
	jogo[0].servico = ServicoIA.new(lento)
	_perguntar(sala, "que horas são?")
	for b: Button in [sala.botao_perguntar, sala.botao_acusar, sala.botao_salao,
			sala.botoes_suspeito["soluco"], sala.caderno.botao_confrontar]:
		verificar(b.disabled, "liberado durante a espera: " + b.text)
	lento.liberar.emit()
	verificar(sala.conversa.get_parsed_text().contains("Resposta atrasada."), "sem resposta")
	verificar(not sala.botao_perguntar.disabled, "continuou travado")
	_fim(jogo)


func test_resposta_velha_e_descartada() -> void:  # ARQ-05
	var jogo := _jogo()
	var partida: PartidaJogo = jogo[0]
	var sala := _ate_o_interrogatorio(jogo[1])
	var lento := ProvedorLento.new()
	partida.servico = ServicoIA.new(lento)
	_perguntar(sala, "que horas são?")
	jogo[1].ir("titulo")
	_apertar(jogo[1].atual.botao_jogar)
	var recebidos := []
	partida.eventos.connect(func(l: Array[Evento]) -> void: recebidos.append_array(l))
	lento.liberar.emit()
	igual(recebidos.size(), 0, "eventos da partida antiga")
	igual(partida.motor.folego("chantilly"), 8, "partida nova alterada")
	_fim(jogo)
