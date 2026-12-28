extends TesteBase
## Vale para todo modelo de personagem que existir em assets/models.

const Caso := preload("res://tests/apoio.gd")


func _com_modelo() -> Array[String]:
	var saida: Array[String] = []
	for s: Dictionary in Caso.caso()["suspeitos"]:
		if ResourceLoader.exists(Suspeito3D.PASTA % s["id"]):
			saida.append(s["id"])
	return saida


func _suspeito(id: String) -> Suspeito3D:
	var s := Suspeito3D.new()
	arvore.root.add_child(s)
	s.mostrar(id)
	return s


func test_ha_pelo_menos_um_modelo() -> void:
	verificar(not _com_modelo().is_empty(), "nenhum modelo")


func test_orcamento_de_triangulos_e_texturas() -> void:  # ART-06 e tabela de modelos
	for id in _com_modelo():
		var s := _suspeito(id)
		var total := 0
		var texturas := {}
		for no in s.find_children("*", "MeshInstance3D", true, false):
			var malha: Mesh = no.mesh
			for i in malha.get_surface_count():
				total += (malha.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
				var m := malha.surface_get_material(i) as BaseMaterial3D
				texturas[m.resource_name] = Vector2i(m.albedo_texture.get_size())
				var imagem := m.albedo_texture.get_image()
				verificar(not imagem.is_compressed(), "textura comprimida: " + m.resource_name)
		verificar(total <= 800, "%s: %d triângulos" % [id, total])
		igual(texturas.get("corpo"), Vector2i(128, 128), "textura do corpo")
		igual(texturas.get("rosto"), Vector2i(256, 128), "atlas do rosto")
		s.free()


func test_troca_as_8_emocoes() -> void:  # ART-06
	for id in _com_modelo():
		var s := _suspeito(id)
		var vistos := {}
		for emocao in LeitorResposta.EMOCOES:
			s.definir_emocao(emocao)
			vistos[s.rosto.get_shader_parameter("uv_deslocamento")] = emocao
		igual(vistos.size(), 8, "quadros diferentes")
		igual(vistos.get(Vector2(0.25, 0.5)), "chocado", "ordem do atlas")
		s.free()


func test_animacoes() -> void:  # ART-07
	for id in _com_modelo():
		var s := _suspeito(id)
		var nomes := ["parado", "falando", "pensando"] + LeitorResposta.GESTOS.slice(1)
		for nome: String in nomes:
			verificar(s.player.has_animation(nome), "%s: falta %s" % [id, nome])
			s.animar(nome)
			igual(s.animacao, nome, "tocando")
		s.animar("voar")
		igual(s.animacao, "parado", "gesto ausente")
		s.free()


func test_sem_modelo_aparece_o_cubo() -> void:
	var s := _suspeito("ninguem")
	igual(s.find_children("*", "MeshInstance3D", true, false).size(), 0 + 1, "cubo")
	s.definir_emocao("bravo")
	s.animar("suar")
	s.free()


func test_interrogatorio_reage_a_fala() -> void:  # UI-03
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_arte.cfg")
	arvore.root.add_child(partida)
	for id in Caso.INICIAIS:
		partida.coletar_prova(id)
	var sala: Control = load("res://scenes/interrogatorio.tscn").instantiate()
	sala.partida = partida
	arvore.root.add_child(sala)
	sala.escolher("banha")
	igual(sala.suspeito3d.id, "banha", "modelo do atual")
	sala._ao_mudar_ocupado(true)
	igual(sala.suspeito3d.animacao, "pensando", "esperando a IA")
	sala._ao_mudar_ocupado(false)
	sala.caderno.partida.motor.perguntar("e a torta?")
	sala.partida.confrontar("D6", "torta_gelada")
	igual([sala.suspeito3d.emocao, sala.suspeito3d.animacao], ["bravo", "bater_mesa"], "reação")
	sala.free()
	partida.free()
