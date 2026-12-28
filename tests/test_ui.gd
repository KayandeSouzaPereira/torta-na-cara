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


func _rolavel(no: Node) -> bool:
	while no != null:
		if no is ScrollContainer:
			return true
		no = no.get_parent()
	return false
