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
		verificar(total <= 10000, "%s: %d triângulos" % [id, total])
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
		var nomes := ["parado", "falando", "pensando", "esgotado"] + LeitorResposta.GESTOS.slice(1)
		for nome: String in nomes:
			verificar(s.player.has_animation(nome), "%s: falta %s" % [id, nome])
			s.animar(nome)
			igual(s.animacao, nome, "tocando")
		s.animar("voar")
		igual(s.animacao, "parado", "gesto ausente")
		s.free()


func test_reacoes_do_corpo_se_alternam() -> void:  # ART-07
	for id in _com_modelo():
		var s := _suspeito(id)
		for emocao: String in LeitorResposta.EMOCOES:
			var vistas := {}
			for nome: String in Suspeito3D.REACOES_DA_EMOCAO[emocao]:
				s.reagir(emocao, "nenhum")
				igual(s.animacao, nome, "%s com %s" % [id, emocao])
				vistas[s.animacao] = true
			verificar(vistas.size() >= 2, "%s sempre igual" % emocao)
		s.free()


func test_respiracao_segue_a_tensao() -> void:  # ART-14
	for id in _com_modelo():
		var s := _suspeito(id)
		var calmo := s.tensao()
		s.definir_emocao("chocado")
		verificar(s.tensao() > calmo, id + ": emoção")
		s.definir_emocao("neutro")
		s.desgaste = 0.8
		igual(s.tensao(), 0.8, "desgaste")
		var tronco: Node3D = s.find_child("Tronco", true, false)
		var alturas := {}
		for i in 40:
			await arvore.process_frame
			alturas[snappedf(tronco.scale.y, 0.001)] = true
			verificar(tronco.scale.y > 0.85 and tronco.scale.y < 1.15, "escala acumulou")
		verificar(alturas.size() > 3, id + ": não respira")
		s.free()


func test_objetos_de_pensar_so_aparecem_pensando() -> void:  # ART-14
	var total := 0
	for id in _com_modelo():
		var s := _suspeito(id)
		for objeto: Node3D in s.find_children("Pensar_*", "Node3D", true, false):
			total += 1
			verificar(not objeto.visible, "%s à mostra" % objeto.name)
			s.animar("pensando")
			verificar(objeto.visible, "%s escondido" % objeto.name)
			s.animar("parado")
	verificar(total >= 3, "tigela, fuê e balão")


func test_bracos_tem_cotovelo() -> void:  # ART-07
	for id in _com_modelo():
		var modelo: Node = (load(Suspeito3D.PASTA % id) as PackedScene).instantiate()
		for lado in ["D", "E"]:
			var antebraco := modelo.find_child("Antebraco" + lado, true, false)
			verificar(antebraco != null and antebraco.get_parent().name == "Braco" + lado,
				"%s: sem cotovelo %s" % [id, lado])
		# O calmo de cada um mexe o braço, não só respira.
		var player: AnimationPlayer = modelo.find_child("AnimationPlayer", true, false)
		var animacao := player.get_animation("parado")
		var mudou := 0.0
		for i in animacao.get_track_count():
			if str(animacao.track_get_path(i)).get_file().contains("raco") \
					and animacao.track_get_type(i) == Animation.TYPE_ROTATION_3D:
				var inicio := animacao.rotation_track_interpolate(i, 0.0)
				for passo in 40:
					mudou = maxf(mudou, inicio.angle_to(
						animacao.rotation_track_interpolate(i, passo * 0.1)))
		verificar(mudou > 0.3, id + ": calmo parado demais")
		modelo.free()


func test_sem_folego_muda_o_repouso() -> void:  # ART-19
	for id in _com_modelo():
		var s := _suspeito(id)
		s.esgotar(true)
		igual(s.animacao, "esgotado", id)
		s.animar("negar")
		igual(s.animacao, "negar", "o gesto ainda vale")
		s.animar("parado")
		igual(s.animacao, "esgotado", "volta esgotado")
		s.esgotar(false)
		igual(s.animacao, "parado", "recuperou")
		s.free()


func test_pose_mantida_nao_se_perde() -> void:  # ART-14
	# O exportador já descartou braços parados na mesma pose a animação inteira.
	# Lê as trilhas sem pôr o modelo na cena: não precisa desenhar.
	for id in _com_modelo():
		var modelo: Node = (load(Suspeito3D.PASTA % id) as PackedScene).instantiate()
		var player: AnimationPlayer = modelo.find_child("AnimationPlayer", true, false)
		var poses := {}
		for nome: String in ["parado", "pensando"]:
			var animacao := player.get_animation(nome)
			for i in animacao.get_track_count():
				var caminho := str(animacao.track_get_path(i))
				if caminho.get_file().begins_with("Braco") \
						and animacao.track_get_type(i) == Animation.TYPE_ROTATION_3D:
					poses[nome + caminho.get_file()] = animacao.rotation_track_interpolate(i, 0.9)
		var mudou := 0.0
		for braco: String in ["BracoD", "BracoE"]:
			mudou = maxf(mudou, (poses["parado" + braco] as Quaternion).angle_to(
				poses["pensando" + braco]))
		verificar(mudou > 0.5, "%s: braços não se mexem ao pensar" % id)
		modelo.free()


func test_os_tres_suspeitos_tem_modelo() -> void:
	igual(_com_modelo().size(), Caso.caso()["suspeitos"].size(), "modelos")


func test_sala_dentro_do_orcamento() -> void:
	var sala: Node = load("res://assets/models/sala_interrogatorio.glb").instantiate()
	var total := 0
	for no in sala.find_children("*", "MeshInstance3D", true, false):
		var malha: Mesh = no.mesh
		for i in malha.get_surface_count():
			total += (malha.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			var m := malha.surface_get_material(i) as BaseMaterial3D
			igual(Vector2i(m.albedo_texture.get_size()), Vector2i(128, 128), "textura")
	verificar(total > 0 and total <= 12000, "%d triângulos" % total)
	sala.free()


func _arrastar(area: Control, de: Vector2, ate: Vector2) -> void:
	var apertar := InputEventMouseButton.new()
	apertar.button_index = MOUSE_BUTTON_LEFT
	apertar.pressed = true
	apertar.position = de
	arvore.root.push_input(apertar, true)
	var mover := InputEventMouseMotion.new()
	mover.button_mask = MOUSE_BUTTON_MASK_LEFT
	mover.position = ate
	mover.relative = ate - de
	arvore.root.push_input(mover, true)
	var soltar := apertar.duplicate()
	soltar.pressed = false
	soltar.position = ate
	arvore.root.push_input(soltar, true)


func test_arrastar_o_mouse_gira_a_vista() -> void:  # ART-11
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_giro.cfg")
	partida.config.dicas_vistas = true  # as dicas cobririam a cena
	arvore.root.add_child(partida)
	for id in Caso.INICIAIS:
		partida.coletar_prova(id)
	var sala: Control = load("res://scenes/interrogatorio.tscn").instantiate()
	sala.partida = partida
	arvore.root.add_child(sala)
	for i in 3:
		await arvore.process_frame
	var centro: Vector2 = sala.area_giro.get_global_rect().get_center()
	# Pelo caminho real do mouse, para pegar controles que roubem o clique.
	_arrastar(sala.area_giro, centro, centro + Vector2(100, 0))
	verificar(absf(sala.orbita.rotation.y + 1.0) < 0.001, "girou %f" % sala.orbita.rotation.y)
	sala.orbita.rotation.y = PI
	await arvore.process_frame
	await arvore.process_frame
	verificar(not sala._fundo.is_empty() and not sala._fundo[0].visible, "parede tapando as costas")
	sala.orbita.rotation.y = 0.0
	await arvore.process_frame
	await arvore.process_frame
	verificar(sala._fundo[0].visible, "parede sumiu de frente")
	sala.orbita.girar(Vector2(0, -10000))
	igual(sala.orbita.rotation.x, Orbita.INCLINACAO_MAXIMA, "limite de inclinação")
	sala.escolher("soluco")
	igual(sala.orbita.rotation, Vector3(Orbita.INCLINACAO, 0, 0), "volta à frente na troca")
	sala.free()
	partida.free()


func test_abertura_anima_o_suspeito_certo() -> void:
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_abertura.cfg")
	arvore.root.add_child(partida)
	for id in Caso.INICIAIS:
		partida.coletar_prova(id)
	var sala: Control = load("res://scenes/interrogatorio.tscn").instantiate()
	sala.partida = partida
	arvore.root.add_child(sala)
	sala.escolher("banha")
	igual([sala.suspeito3d.id, sala.suspeito3d.animacao], ["banha", "falando"], "abertura")
	sala.free()
	partida.free()


func test_cena_do_titulo() -> void:  # ART-12, UI-01
	var cena: Node = load("res://assets/models/cena_do_crime.glb").instantiate()
	var total := 0
	for no in cena.find_children("*", "MeshInstance3D", true, false):
		var malha: Mesh = no.mesh
		for i in malha.get_surface_count():
			total += (malha.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	verificar(total > 0 and total <= 16000, "%d triângulos" % total)
	cena.free()
	var fonte: Font = load("res://assets/fonts/Shrikhand-Regular.ttf")
	for letra in "áàâãéêíóôõúçÁÀÂÃÉÊÍÓÔÕÚÇ":
		verificar(fonte.has_char(letra.unicode_at(0)), "fonte sem " + letra)
	verificar(FileAccess.file_exists("res://assets/fonts/OFL.txt"), "sem a licença")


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


func test_os_modelos_tem_costas() -> void:  # ART-08
	# Faces viradas para dentro somem no jogo. De frente e de costas tem de haver
	# área parecida virada para fora. O rosto fica de fora, pois só existe de frente.
	for id in _com_modelo():
		var modelo: Node = (load(Suspeito3D.PASTA % id) as PackedScene).instantiate()
		var frente := 0.0
		var costas := 0.0
		for no: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
			if no.name == "Rosto":
				continue
			for i in no.mesh.get_surface_count():
				var dados: Array = no.mesh.surface_get_arrays(i)
				var v: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
				var n: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
				var t: PackedInt32Array = dados[Mesh.ARRAY_INDEX]
				for k in range(0, t.size(), 3):
					var area := (v[t[k + 1]] - v[t[k]]).cross(v[t[k + 2]] - v[t[k]]).length()
					var z := (n[t[k]] + n[t[k + 1]] + n[t[k + 2]]).normalized().z
					if z > 0.9:
						frente += area
					elif z < -0.9:
						costas += area
		verificar(costas > frente * 0.6, "%s: costas %.1f, frente %.1f" % [id, costas, frente])
		modelo.free()


func test_cenario_usa_billboards() -> void:  # ART-22
	var mundo := Node3D.new()
	arvore.root.add_child(mundo)
	Enfeites.salao(mundo)
	var no_salao := mundo.get_child_count()
	verificar(no_salao >= 17, "poucos enfeites: %d" % no_salao)
	Enfeites.sala(mundo)
	verificar(mundo.get_child_count() > no_salao, "sala sem enfeite")
	for e: Enfeites in mundo.get_children():
		verificar(e.texture != null, "sem desenho: " + e.name)
		verificar(e.billboard != BaseMaterial3D.BILLBOARD_DISABLED, "não olha a câmera: " + e.name)
	mundo.free()


func test_investigados_esperam_nos_cantos() -> void:  # ART-23
	var mundo := Node3D.new()
	arvore.root.add_child(mundo)
	var suspeitos: Array = Caso.caso()["suspeitos"]
	CenaDoCrime.montar(mundo, suspeitos)
	var sentados := mundo.get_children().filter(func(n: Node) -> bool: return n is Suspeito3D)
	igual(sentados.size(), suspeitos.size(), "um por suspeito")
	var cantos := {}
	for s: Suspeito3D in sentados:
		cantos[s.position] = true
		verificar(absf(s.position.x) >= 4.5, "longe do canto: " + s.id)
	igual(cantos.size(), suspeitos.size(), "dois no mesmo lugar")
	var candelabros := mundo.get_children().filter(
		func(n: Node) -> bool: return n is Enfeites and n.name.begins_with("candelabro"))
	igual(candelabros.size(), CenaDoCrime.CANDELABROS.size(), "candelabros")
	mundo.free()


func test_garcom_assiste_ao_fundo() -> void:  # ART-23
	var mundo := Node3D.new()
	arvore.root.add_child(mundo)
	CenaDoCrime.montar(mundo, Caso.caso()["suspeitos"])
	var garcom: Node3D = mundo.get_node_or_null("Garcom")
	verificar(garcom != null, "sem garçom")
	if garcom != null:
		verificar(garcom.position.z < -3.5, "não está ao fundo")
	mundo.free()

