extends SceneTree
## Fotografa a cena de cada final, em preto e branco, em assets/finais/<final>.png (ART-24).
## Precisa de janela. Uso: godot --path . -s tools/fotos_finais.gd

const DESTINO := "res://assets/finais/%s.png"
const TAMANHO := Vector2i(200, 168)

var mundo: SubViewport
var camera: Camera3D


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	Ps1.reduzir_tremor(true)
	for nome: String in ["perfeito", "bom", "fraco", "errado"]:
		_estudio()
		call("_" + nome)
		for i in 40:
			await process_frame
		await RenderingServer.frame_post_draw
		var foto := _revelar(mundo.get_texture().get_image())
		foto.save_png(ProjectSettings.globalize_path(DESTINO % nome))
		print("OK ", nome)
		mundo.free()
	quit()


func _estudio() -> void:
	var visor := Visor.new()
	mundo = visor.tela3d
	visor.remove_child(mundo)
	visor.free()
	mundo.size = TAMANHO
	mundo.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(mundo)
	camera = mundo.find_children("*", "Camera3D", true, false)[0]
	var ambiente: Environment = (mundo.find_children("*", "WorldEnvironment", true, false)[0]
		as WorldEnvironment).environment
	ambiente.background_color = Color(0.16, 0.16, 0.16)
	ambiente.ambient_light_color = Color(0.45, 0.45, 0.45)
	(mundo.find_children("*", "DirectionalLight3D", true, false)[0] as Light3D).light_energy = 0.45


func _olhar(de: Vector3, para: Vector3, abertura: float) -> void:
	camera.fov = abertura
	camera.look_at_from_position(de, para)


func _foco(de: Vector3, para: Vector3, energia: float) -> void:
	var foco := SpotLight3D.new()
	foco.light_energy = energia
	foco.spot_range = 16.0
	foco.spot_angle = 32.0
	foco.spot_attenuation = 0.4
	mundo.add_child(foco)
	foco.look_at_from_position(de, para)


## Uma cor lisa no mesmo shader dos modelos.
func _tinta(tom: float) -> ShaderMaterial:
	var imagem := Image.create(2, 2, false, Image.FORMAT_RGB8)
	imagem.fill(Color(tom, tom, tom))
	return Ps1.material(ImageTexture.create_from_image(imagem))


func _peca(forma: Mesh, tom: float, onde: Vector3, giro := Vector3.ZERO) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	no.mesh = forma
	no.material_override = _tinta(tom)
	no.position = onde
	no.rotation_degrees = giro
	mundo.add_child(no)
	return no


func _caixa(tamanho: Vector3, tom: float, onde: Vector3, giro := Vector3.ZERO) -> MeshInstance3D:
	var forma := BoxMesh.new()
	forma.size = tamanho
	return _peca(forma, tom, onde, giro)


func _bola(raio: float, tom: float, onde: Vector3, achatar := Vector3.ONE) -> void:
	var forma := SphereMesh.new()
	forma.radius = raio
	forma.height = raio * 2.0
	forma.radial_segments = 8
	forma.rings = 4
	_peca(forma, tom, onde).scale = achatar


func _letreiro(texto: String, onde: Vector3, tamanho: int, tom: float) -> void:
	var r := Label3D.new()
	r.text = texto
	r.font = Estilo.MAQUINA
	r.font_size = tamanho
	r.pixel_size = 0.01
	r.outline_size = 0
	r.modulate = Color(tom, tom, tom)
	r.position = onde
	mundo.add_child(r)


func _reu(id: String, emocao: String, animacao: String, instante: float) -> Suspeito3D:
	var s := Suspeito3D.new()
	mundo.add_child(s)
	s.mostrar(id)
	s.definir_emocao(emocao)
	s.animar(animacao)
	s.player.play(s.animacao)
	s.player.seek(instante, true)
	s.player.pause()
	s.set_process(false)
	return s


func _objeto(caminho: String, onde: Vector3, escala: float, giro := Vector3.ZERO) -> void:
	var no: Node3D = (load(caminho) as PackedScene).instantiate()
	Suspeito3D.vestir(no)
	no.position = onde
	no.scale = Vector3.ONE * escala
	no.rotation_degrees = giro
	mundo.add_child(no)


## A cadeira do salão: foi feita para quem senta na escala 0,7.
func _cadeira() -> void:
	_objeto(CenaDoCrime.CADEIRA, Vector3.ZERO, 1.0 / 0.7)


## Foto de ficha: a parede com as alturas, a placa e o choro da confissão.
func _perfeito() -> void:
	_caixa(Vector3(9, 8, 0.2), 0.72, Vector3(0, 3, -1.3))
	for i in 11:
		var altura := 0.6 + i * 0.4
		_caixa(Vector3(9, 0.045, 0.05), 0.2, Vector3(0, altura, -1.17))
		_letreiro(str(80 + i * 10), Vector3(-2.05, altura + 0.17, -1.1), 30, 0.1)
	_reu("banha", "triste", "falando2", 0.34)
	_caixa(Vector3(2.1, 0.62, 0.12), 0.08, Vector3(0, 0.78, 1.05))
	_letreiro("Nº 001", Vector3(0, 0.78, 1.13), 44, 0.95)
	_objeto("res://assets/models/prova_ketchup_monogramado.glb", Vector3(1.55, 0.2, 1.0), 0.55)
	_foco(Vector3(-1.5, 6.0, 5.0), Vector3(0, 2.0, 0), 1.7)
	_olhar(Vector3(0, 2.6, 8.2), Vector3(0, 2.05, 0), 30.0)


## Atrás das grades, com a tortada do delegado na lente.
func _bom() -> void:
	_caixa(Vector3(10, 9, 0.2), 0.34, Vector3(0, 3, -1.5))
	for linha in 9:
		_caixa(Vector3(10, 0.035, 0.05), 0.15, Vector3(0, linha * 0.55, -1.38))
	_cadeira()
	_reu("banha", "bravo", "cruzar_bracos", 1.5)
	var barra := CylinderMesh.new()
	barra.top_radius = 0.055
	barra.bottom_radius = 0.055
	barra.height = 8.0
	barra.radial_segments = 8
	for i in 7:
		_peca(barra, 0.55, Vector3(-2.1 + i * 0.7, 2.5, 1.3))
	for altura: float in [0.55, 3.55]:
		_caixa(Vector3(5.0, 0.13, 0.13), 0.5, Vector3(0, altura, 1.3))
	for gota: Array in [[1.35, 3.35, 0.5], [1.0, 3.0, 0.26], [1.75, 2.9, 0.2], [0.85, 3.55, 0.18],
			[1.5, 2.55, 0.11], [1.2, 2.3, 0.07]]:
		_bola(gota[2], 0.97, Vector3(gota[0], gota[1], 1.9), Vector3(1.0, 0.85, 0.35))
	_bola(0.11, 0.3, Vector3(1.3, 3.38, 2.15))  # a cereja
	_foco(Vector3(2.5, 6.5, 5.0), Vector3(0, 1.8, 0), 1.9)
	_olhar(Vector3(0, 2.5, 8.6), Vector3(0, 2.05, 0), 30.0)


## Solto e sorridente, na porta do restaurante novo.
func _fraco() -> void:
	_caixa(Vector3(10, 9, 0.2), 0.5, Vector3(0, 3, -1.4))
	for i in 11:
		_caixa(Vector3(0.46, 0.5, 0.9), 0.92 if i % 2 == 0 else 0.22,
			Vector3(-2.3 + i * 0.46, 4.05, -0.85), Vector3(28, 0, 0))
	_caixa(Vector3(3.5, 0.75, 0.14), 0.1, Vector3(0, 4.72, -0.6))
	_letreiro("INOCENTE", Vector3(0, 4.72, -0.5), 62, 0.97)
	_cadeira()
	_reu("banha", "feliz", "comemorar", 0.3)
	# A mesa posta na frente dele.
	_caixa(Vector3(2.9, 0.12, 0.8), 0.93, Vector3(0, 1.0, 1.25))
	_caixa(Vector3(2.8, 1.1, 0.08), 0.8, Vector3(0, 0.42, 1.62))
	_objeto("res://assets/models/prova_torta_gelada.glb", Vector3(-0.85, 1.07, 1.3), 0.36)
	_objeto("res://assets/models/prova_ketchup_monogramado.glb", Vector3(0.95, 1.06, 1.3), 0.3)
	_foco(Vector3(1.0, 7.0, 6.0), Vector3(0, 2.2, 0), 1.7)
	_olhar(Vector3(0, 3.1, 9.6), Vector3(0, 2.6, 0), 30.0)


## O presente na mesa da delegacia: uma torta muito dura, que já rachou o tampo.
func _errado() -> void:
	_caixa(Vector3(12, 9, 0.2), 0.3, Vector3(0, 2, -2.6))
	_caixa(Vector3(6.4, 0.3, 3.2), 0.42, Vector3(0, -0.15, 0))
	for trinca: Array in [[-1.25, 0.5, 35.0, 0.9], [-1.7, 0.95, 70.0, 0.6], [1.2, 0.6, -40.0, 1.0],
			[1.75, 0.55, 10.0, 0.6], [0.2, 1.2, 80.0, 0.7]]:
		_caixa(Vector3(trinca[3], 0.02, 0.06), 0.05, Vector3(trinca[0], 0.01, trinca[1]),
			Vector3(0, trinca[2], 0))
	_objeto("res://assets/models/prova_torta_gelada.glb", Vector3.ZERO, 1.15, Vector3(0, 20, 0))
	_caixa(Vector3(1.25, 0.05, 0.68), 0.9, Vector3(1.45, 0.03, 1.0), Vector3(0, -18, 0))
	var cartao := Label3D.new()
	cartao.text = "PARA O\nINSPETOR"
	cartao.font = Estilo.MAQUINA
	cartao.font_size = 34
	cartao.pixel_size = 0.0065
	cartao.outline_size = 0
	cartao.modulate = Color(0.05, 0.05, 0.05)
	cartao.position = Vector3(1.45, 0.07, 1.0)
	cartao.rotation_degrees = Vector3(-90, -18, 0)
	mundo.add_child(cartao)
	_foco(Vector3(-2.0, 5.0, 2.5), Vector3.ZERO, 1.8)
	_olhar(Vector3(0, 3.6, 5.0), Vector3(0, 0.45, 0.1), 38.0)


## Preto e branco de filme: contraste, vinheta e grão. A semente fixa não muda o PNG à toa.
func _revelar(imagem: Image) -> Image:
	imagem.convert(Image.FORMAT_RGB8)
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 1
	var centro := Vector2(TAMANHO) / 2.0
	for y in imagem.get_height():
		for x in imagem.get_width():
			var tom := imagem.get_pixel(x, y).get_luminance()
			tom = clampf((tom - 0.45) * 1.2 + 0.47, 0.0, 1.0)
			var longe := ((Vector2(x, y) - centro) / centro).length()
			tom *= 1.0 - 0.45 * smoothstep(0.6, 1.4, longe)
			tom = clampf(tom * 0.92 + 0.05 + sorte.randf_range(-0.035, 0.035), 0.0, 1.0)
			imagem.set_pixel(x, y, Color(tom, tom, tom))
	return imagem
