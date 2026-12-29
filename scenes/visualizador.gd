class_name Visualizador
extends SubViewportContainer
## A pista em 3D, girando sozinha; arrastar o mouse gira à mão (UI-11).

const CAMINHO := "res://assets/models/prova_%s.glb"
const CONTORNO := preload("res://shaders/contorno.gdshader")
const FELTRO := Color(0.20, 0.15, 0.20)
## Radianos por segundo, sozinho, e por pixel arrastado.
const GIRO := 0.8
const PASSO := 0.012

var id: String = ""
var pivo: Node3D

var _camera: Camera3D
var _arrastando: bool = false


func _init(lado: int = 192, ampliacao: int = 2) -> void:
	custom_minimum_size = Vector2(lado, lado)
	stretch = true
	stretch_shrink = ampliacao
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var tela := SubViewport.new()
	tela.own_world_3d = true
	tela.msaa_3d = Viewport.MSAA_DISABLED
	add_child(tela)

	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	# De cima e de frente, como nas fotos.
	_camera.position = Vector3(0.0, 6.0, 5.0)
	_camera.rotation.x = -atan2(6.0, 5.0)
	tela.add_child(_camera)

	var traco := MeshInstance3D.new()
	var quadro := QuadMesh.new()
	quadro.size = Vector2(2, 2)
	traco.mesh = quadro
	traco.material_override = ShaderMaterial.new()
	traco.material_override.shader = CONTORNO
	traco.extra_cull_margin = 16384.0
	_camera.add_child(traco)

	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = FELTRO
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.6, 0.58, 0.62)
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	tela.add_child(mundo)

	var luz := DirectionalLight3D.new()
	luz.rotation = Vector3(-0.9, -0.6, 0.0)
	luz.light_color = Color(1.0, 0.93, 0.8)
	tela.add_child(luz)

	pivo = Node3D.new()
	tela.add_child(pivo)


static func existe(p_id: String) -> bool:
	return ResourceLoader.exists(CAMINHO % p_id)


func mostrar(p_id: String) -> void:
	if p_id == id:
		return
	id = p_id
	pivo.rotation = Vector3.ZERO
	for filho in pivo.get_children():
		pivo.remove_child(filho)
		filho.queue_free()
	if not existe(id):
		return
	var modelo: Node3D = (load(CAMINHO % id) as PackedScene).instantiate()
	Suspeito3D.vestir(modelo)
	pivo.add_child(modelo)
	# Centra no meio do objeto e enquadra de modo que caiba em qualquer ângulo.
	var caixa := caixa_de(modelo)
	modelo.position = -caixa.get_center()
	var largura := Vector2(caixa.size.x, caixa.size.z).length()
	# Visto de cima, a altura na tela soma a do objeto com a profundidade.
	_camera.size = maxf(largura, caixa.size.y * 0.65 + largura * 0.77) * 1.1


## A caixa que envolve todas as peças do modelo.
static func caixa_de(modelo: Node) -> AABB:
	var caixa := AABB()
	var primeira := true
	for no: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		var propria := no.transform * no.mesh.get_aabb()
		caixa = propria if primeira else caixa.merge(propria)
		primeira = false
	return caixa


func _process(delta: float) -> void:
	if not _arrastando and is_visible_in_tree():
		pivo.rotation.y = wrapf(pivo.rotation.y + GIRO * delta, -PI, PI)


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		_arrastando = evento.pressed
	elif evento is InputEventMouseMotion and _arrastando:
		girar(evento.relative)


func girar(arrasto: Vector2) -> void:
	pivo.rotation.y = wrapf(pivo.rotation.y + arrasto.x * PASSO, -PI, PI)
	pivo.rotation.x = clampf(pivo.rotation.x + arrasto.y * PASSO, -0.8, 0.8)
