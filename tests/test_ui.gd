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
	verificar(salao.polaroid.visible and salao.foto.texture == Polaroid.foto(id), "polaroid")
	verificar(salao.achado.text.contains(partida.motor.prova(id)["descricao"]), "descrição")
	verificar(salao.achado.visible_ratio < 1.0, "apareceu de uma vez")
	var clique := InputEventMouseButton.new()
	clique.pressed = true
	salao.achado.gui_input.emit(clique)
	igual(salao.achado.visible_ratio, 1.0, "clique completa")
	salao.free()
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


func _rolavel(no: Node) -> bool:
	while no != null:
		if no is ScrollContainer:
			return true
		no = no.get_parent()
	return false
