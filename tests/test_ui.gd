extends TesteBase


func test_fontes_tem_os_acentos_e_o_tema_usa_20px_ou_mais() -> void:  # UI-01
	for fonte: Font in [Estilo.MAO, Estilo.MAQUINA]:
		for letra in "áàâãéêíóôõúçÁÀÂÃÉÊÍÓÔÕÚÇ":
			verificar(fonte.has_char(letra.unicode_at(0)), "%s sem %s" % [fonte.resource_path, letra])
	var tema := Estilo.tema()
	verificar(tema.default_font == Estilo.MAO, "fonte do tema")
	verificar(tema.default_font_size >= 20, "tamanho")


func test_telas_cabem_na_janela() -> void:  # UI-07
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_ui.cfg")
	arvore.root.add_child(partida)
	var principal: Control = load("res://scenes/principal.tscn").instantiate()
	principal.partida = partida
	arvore.root.add_child(principal)
	for destino in ["titulo", "configuracao", "jogar", "interrogatorio", "acusacao", "final:bom"]:
		if destino == "interrogatorio":
			for p: Dictionary in partida.motor.dados()["provas"]:
				partida.coletar_prova(p["id"])
		if destino != "titulo":  # o jogo já abre nele
			principal.ir(destino)
		for i in 3:
			await arvore.process_frame
		var janela := Rect2(-1, -1, 962, 722)
		for b: Button in principal.atual.find_children("*", "Button", true, false):
			# Itens dentro de uma rolagem podem passar da borda.
			if b.is_visible_in_tree() and not _rolavel(b):
				verificar(janela.encloses(b.get_global_rect()),
					"%s: '%s' fora da janela %s" % [destino, b.text, b.get_global_rect()])
		verificar(principal.atual.get_combined_minimum_size().y <= 720, destino + ": alto demais")
	principal.free()
	partida.free()


func test_toda_prova_tem_foto_e_o_texto_se_revela() -> void:  # ART-16, UI-09
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_polaroid.cfg")
	arvore.root.add_child(partida)
	for p: Dictionary in partida.motor.dados()["provas"]:
		verificar(Polaroid.foto(p["id"]) != null, "sem foto: " + p["id"])
	var salao: Control = load("res://scenes/salao.tscn").instantiate()
	salao.partida = partida
	arvore.root.add_child(salao)
	var id: String = salao.botoes_ponto.keys()[0]
	salao.examinar(id)
	verificar(salao.polaroid.visible and salao.foto.id == id, "polaroid")
	verificar(salao.achado.text.contains(partida.motor.prova(id)["descricao"]), "descrição")
	verificar(salao.achado.visible_ratio < 1.0, "apareceu de uma vez")
	var clique := InputEventMouseButton.new()
	clique.pressed = true
	salao.achado.gui_input.emit(clique)
	igual(salao.achado.visible_ratio, 1.0, "clique completa")
	await arvore.process_frame
	salao.queue_free()
	await arvore.process_frame
	var sala: Control = load("res://scenes/interrogatorio.tscn").instantiate()
	sala.partida = partida
	arvore.root.add_child(sala)
	var caderno: Control = sala.caderno
	caderno.botoes_prova[id].button_pressed = true
	igual(caderno.descricao.text, partida.motor.prova(id)["descricao"], "ficha da pista")
	verificar(caderno.botoes_prova[id].icon == Polaroid.foto(id), "foto no caderno")
	verificar(caderno.descricao.visible_ratio < 1.0, "caderno: apareceu de uma vez")
	sala.free()
	partida.free()


func test_salao_tem_um_ponto_clicavel_por_prova_inicial() -> void:  # T08, INT-02, ART-20
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_salao.cfg")
	arvore.root.add_child(partida)
	var salao: Control = load("res://scenes/salao.tscn").instantiate()
	salao.partida = partida
	arvore.root.add_child(salao)
	await arvore.process_frame
	await arvore.process_frame
	igual(salao.botoes_ponto.size(), 5, "pontos")
	# Todos à vista, acima do bloco, sem um em cima do outro.
	var caixas: Array[Rect2] = []
	for id: String in salao.botoes_ponto:
		var caixa: Rect2 = salao.botoes_ponto[id].get_global_rect()
		verificar(Rect2(0, 0, 960, 500).encloses(caixa), "%s fora da vista: %s" % [id, caixa])
		for outra in caixas:
			verificar(not outra.intersects(caixa), id + " tapa outro ponto")
		caixas.append(caixa)
	verificar(not salao.botao_interrogar.visible, "interrogar cedo demais")
	for id: String in salao.botoes_ponto:
		salao.botoes_ponto[id].pressed.emit()
	verificar(salao.botao_interrogar.visible, "não liberou o interrogatório")
	salao.botao_fatos.pressed.emit()
	verificar(salao.achado.text.begins_with("- "), "fatos")
	await arvore.process_frame
	salao.queue_free()
	await arvore.process_frame
	partida.free()


func test_conversa_aparece_letra_a_letra_e_dicas_so_uma_vez() -> void:  # UI-02, UI-05, UI-06
	DirAccess.remove_absolute("user://teste_dicas.cfg")
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_dicas.cfg")
	arvore.root.add_child(partida)
	for p: Dictionary in partida.motor.dados()["provas"]:
		partida.coletar_prova(p["id"])
	var sala: Control = load("res://scenes/interrogatorio.tscn").instantiate()
	sala.partida = partida
	arvore.root.add_child(sala)
	verificar(sala.dicas.visible, "sem dicas na primeira vez")
	sala.botao_entendi.pressed.emit()
	verificar(not sala.dicas.visible, "dicas não fecharam")
	var lida := Config.new("user://teste_dicas.cfg")
	lida.carregar()
	verificar(lida.dicas_vistas, "não lembrou")
	verificar(sala.carimbo.visible, "sem carimbo na anotação")
	verificar(sala.conversa.visible_characters >= 0, "apareceu de uma vez")
	var clique := InputEventMouseButton.new()
	clique.pressed = true
	clique.button_index = MOUSE_BUTTON_LEFT
	sala.conversa.gui_input.emit(clique)
	igual(sala.conversa.visible_characters, -1, "clique completa")
	sala.atualizar()
	igual(sala.conversa.visible_characters, -1, "o que já foi lido não se reescreve")
	sala.voz.calar()
	await arvore.create_timer(0.2).timeout
	sala.queue_free()
	await arvore.process_frame
	partida.free()
	DirAccess.remove_absolute("user://teste_dicas.cfg")


func test_todo_evento_tem_som() -> void:  # T11
	for nome in Sons.NOMES:
		var dados: PackedByteArray = Sons.som(nome).data
		var pico := 0
		for i in range(0, dados.size(), 2):
			pico = maxi(pico, absi(dados.decode_s16(i)))
		verificar(pico > 3000, nome + ": mudo")
	for gesto: String in Sons.DO_GESTO:
		verificar(gesto in LeitorResposta.GESTOS and Sons.DO_GESTO[gesto] in Sons.NOMES, gesto)
	var sons := Sons.new()
	arvore.root.add_child(sons)
	Sons.tocar("carimbo")
	igual(Sons.ultimo, "carimbo", "não tocou")
	Sons.tocar("nao_existe")
	igual(Sons.ultimo, "carimbo", "nome inválido")
	await arvore.process_frame
	sons.queue_free()
	await arvore.create_timer(0.2).timeout


func test_cada_suspeito_tem_voz_propria() -> void:  # ART-17
	var caso: Array = load("res://tests/apoio.gd").caso()["suspeitos"]
	var sons := {}
	for s: Dictionary in caso:
		var silabas := Voz.silabas(s["voz"])
		igual(silabas.size(), 5, "uma por vogal")
		var dados: PackedByteArray = silabas[0].data
		var pico := 0
		for i in range(0, dados.size(), 2):
			pico = maxi(pico, absi(dados.decode_s16(i)))
		verificar(pico > 3000, s["id"] + ": mudo")
		sons[dados] = true
	igual(sons.size(), caso.size(), "timbres diferentes")
	igual(Voz.roteiro("Ai, meu penteado!").count(true), 5, "sílabas")
	verificar(Voz.roteiro("a ".repeat(200)).size() <= Voz.MAXIMO_DE_SILABAS, "fala sem fim")
	var voz := Voz.new()
	arvore.root.add_child(voz)
	voz.falar("Que calúnia?", caso[0]["voz"], "nervoso")
	var apressado := voz.passo
	voz.falar("Que calúnia?", caso[0]["voz"], "triste")
	verificar(voz.passo > apressado, "a emoção não muda a pressa")
	await arvore.process_frame
	await arvore.process_frame
	verificar(voz.stream != null, "não tocou")
	voz.calar()
	verificar(voz.fila.is_empty() and not voz.playing, "não calou")
	# O servidor de áudio solta o som no quadro seguinte.
	await arvore.create_timer(0.2).timeout
	voz.free()


func test_configuracao_salva_video_e_audio() -> void:  # UI-10
	var tela: Control = load("res://scenes/configuracao.tscn").instantiate()
	tela.config = Config.new("user://teste_opcoes.cfg")
	arvore.root.add_child(tela)
	igual(tela.abas.get_tab_count(), 3, "abas")
	tela.caixa_tela_cheia.button_pressed = true
	tela.caixa_vsync.button_pressed = false
	tela.barra_volume.value = 0
	tela.caixa_voz.button_pressed = false
	tela.salvar()
	var lida := Config.new("user://teste_opcoes.cfg")
	lida.carregar()
	igual([lida.tela_cheia, lida.vsync, lida.volume, lida.voz_ligada], [true, false, 0.0, false], "salvo")
	verificar(AudioServer.is_bus_mute(0), "volume zero não emudeceu")
	var voz := Voz.new()
	arvore.root.add_child(voz)
	voz.falar("Calado.", {}, "neutro")
	verificar(voz.fila.is_empty(), "falou com a voz desligada")
	voz.free()
	tela.free()
	Config.new().aplicar()  # devolve o padrão aos outros testes
	DirAccess.remove_absolute("user://teste_opcoes.cfg")


func test_pista_gira_e_abre_de_perto() -> void:  # UI-11
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_lupa.cfg")
	arvore.root.add_child(partida)
	var vista := Visualizador.new()
	arvore.root.add_child(vista)
	for p: Dictionary in partida.motor.dados()["provas"]:
		partida.coletar_prova(p["id"])
		vista.mostrar(p["id"])
		igual(vista.pivo.get_child_count(), 1, "sem modelo: " + p["id"])
	var antes := vista.pivo.rotation.y
	await arvore.process_frame
	await arvore.process_frame
	verificar(vista.pivo.rotation.y != antes, "não gira")
	antes = vista.pivo.rotation.y
	vista.girar(Vector2(20, 0))
	verificar(absf(wrapf(vista.pivo.rotation.y - antes - 0.24, -PI, PI)) < 0.001, "arraste")
	vista.free()
	var sala: Control = load("res://scenes/interrogatorio.tscn").instantiate()
	sala.partida = partida
	arvore.root.add_child(sala)
	var id: String = sala.caderno.botoes_prova.keys()[0]
	sala.caderno.botoes_prova[id].button_pressed = true
	sala.caderno.botao_de_perto.pressed.emit()
	verificar(sala.lupa.visible and sala.lupa.vista.id == id, "não abriu")
	sala.visible = false
	verificar(not sala.lupa.visible, "ficou aberta")
	sala.free()
	partida.free()


func test_suor_so_com_tensao_alta() -> void:  # ART-18
	var s := Suspeito3D.new()
	arvore.root.add_child(s)
	s.mostrar("banha")
	await arvore.process_frame
	verificar(not s.suor.emitting, "suando calmo")
	s.definir_emocao("chocado")
	await arvore.process_frame
	await arvore.process_frame
	verificar(s.suor.emitting, "sem suor")
	s.free()


func _rolavel(no: Node) -> bool:
	while no != null:
		if no is ScrollContainer:
			return true
		no = no.get_parent()
	return false


func test_servico_pronto_preenche_e_nao_leva_a_chave_de_outro() -> void:  # IA-18
	var config := Config.new("user://teste_servico.cfg")
	config.base_url = "https://exemplo.test/v1"
	config.chave_salva = "chave-do-outro"
	var tela: Control = load("res://scenes/configuracao.tscn").instantiate()
	tela.config = config
	arvore.root.add_child(tela)
	igual(tela.escolha_servico.selected, 0, "outro serviço")
	tela.escolher_servico(2)
	verificar(Config.url_permitida(tela.campo_url.text), "endereço")
	verificar(tela.campo_url.text.contains("groq"), "não é o Groq")
	verificar(not tela.campo_modelo.text.is_empty(), "modelo")
	igual(tela.campo_chave.text, "", "a chave foi junto")
	verificar(not tela.caixa_sem_ia.button_pressed, "continuou sem IA")
	verificar(tela.situacao.text.contains("console.groq.com"), "sem instrução")
	tela.campo_chave.text = "chave-do-groq"
	tela.escolher_servico(2)
	igual(tela.campo_chave.text, "chave-do-groq", "apagou a chave do mesmo serviço")
	tela.free()
	igual(config.chave_salva, "chave-do-outro", "mexeu sem salvar")


func test_prova_usada_ganha_marca_e_continua_disponivel() -> void:  # UI-12
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_usada.cfg")
	partida.config.dicas_vistas = true
	arvore.root.add_child(partida)
	var motor: MotorCaso = partida.motor
	for p: Dictionary in motor.dados()["provas"]:
		if p["inicial"]:
			motor.coletar_prova(p["id"])
	var prova := ""
	var alvo: Dictionary = {}
	for d: Dictionary in motor.dados()["depoimentos"]:
		for id: String in d["refutado_por"]:
			if prova.is_empty() and motor.tem_prova(id):
				prova = id
				alvo = d
	verificar(not prova.is_empty(), "nenhuma prova inicial desmente algo")
	var sala: Control = load("res://scenes/interrogatorio.tscn").instantiate()
	sala.partida = partida
	arvore.root.add_child(sala)
	motor.entrar(alvo["suspeito"])
	motor._anotar(alvo, [] as Array[Evento])
	var caderno: Control = sala.caderno
	caderno.atualizar()
	caderno.botoes_prova[prova].button_pressed = true
	verificar(not caderno.descricao.text.contains("desmentiu"), "marcada antes de usar")
	motor.confrontar(alvo["id"], prova)
	caderno.atualizar()
	igual(motor.derrubados_por(prova), [alvo["id"]] as Array[String], "uso registrado")
	verificar(caderno.descricao.text.contains("Desmentiu: “" + alvo["texto"].left(10)), "ficha não diz o que ela derrubou")
	verificar(not caderno.botoes_prova[prova].disabled, "prova ficou bloqueada")
	motor.carregar(motor.dados())
	verificar(motor.derrubados_por(prova).is_empty(), "uso sobrou para a partida nova")
	sala.free()
	partida.free()



func test_cada_final_tem_foto_em_preto_e_branco() -> void:  # ART-24, UI-13
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_finais.cfg")
	arvore.root.add_child(partida)
	var fotos := {}
	for nome: String in partida.motor.dados()["acusacao"]["finais"]:
		var tela: Control = load("res://scenes/final.tscn").instantiate()
		tela.partida = partida
		tela.resultado = nome
		arvore.root.add_child(tela)
		verificar(tela.foto != null and tela.foto.texture != null, "sem foto: " + nome)
		var imagem: Image = tela.foto.texture.get_image()
		var colorido := 0
		for y in range(0, imagem.get_height(), 7):
			for x in range(0, imagem.get_width(), 7):
				var c := imagem.get_pixel(x, y)
				if absf(c.r - c.g) > 0.02 or absf(c.g - c.b) > 0.02:
					colorido += 1
		igual(colorido, 0, "foto colorida: " + nome)
		fotos[imagem.get_data().hex_encode().md5_text()] = nome
		tela.free()
	igual(fotos.size(), 4, "cada final com a sua foto")
	partida.free()
