class_name Visor
extends SubViewportContainer
## O 3D é desenhado em 480x360 e ampliado 2x sem suavização (ART-02). A interface
## fica por cima, fora daqui (ART-03).

const AMPLIACAO := 2
const CONTORNO := preload("res://shaders/contorno.gdshader")
const TAMANHO := Vector2(960, 720)
const FUNDO := Color(0.24, 0.07, 0.11)  # vinho

var tela3d: SubViewport
var camera: Camera3D

var _ambiente: Environment
var _luz: DirectionalLight3D


func _init() -> void:
	stretch = true
	stretch_shrink = AMPLIACAO
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = TAMANHO

	tela3d = SubViewport.new()
	tela3d.own_world_3d = true
	tela3d.msaa_3d = Viewport.MSAA_DISABLED
	tela3d.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	add_child(tela3d)

	camera = Camera3D.new()
	camera.fov = 40.0
	tela3d.add_child(camera)

	var traco := MeshInstance3D.new()
	var quadro := QuadMesh.new()
	quadro.size = Vector2(2, 2)  # cobre a tela no espaço de recorte
	traco.mesh = quadro
	traco.material_override = ShaderMaterial.new()
	traco.material_override.shader = CONTORNO
	traco.extra_cull_margin = 16384.0
	camera.add_child(traco)

	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = FUNDO
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.55, 0.52, 0.5)
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	tela3d.add_child(mundo)
	_ambiente = ambiente

	var luz := DirectionalLight3D.new()
	luz.rotation = Vector3(-0.6, 0.5, 0.0)
	luz.light_energy = 0.75
	tela3d.add_child(luz)
	_luz = luz


## Penumbra azulada, um foco quente no suspeito e o luar de lado (ART-15).
func noir() -> void:
	_ambiente.background_color = Color(0.03, 0.02, 0.05)
	_ambiente.ambient_light_color = Color(0.24, 0.24, 0.4)
	_luz.light_color = Color(0.45, 0.55, 0.85)
	_luz.light_energy = 0.12

	var foco := SpotLight3D.new()
	foco.light_color = Color(1.0, 0.86, 0.62)
	foco.light_energy = 3.0
	foco.spot_range = 14.0
	foco.spot_angle = 27.0
	foco.spot_angle_attenuation = 0.35
	foco.spot_attenuation = 0.5
	foco.shadow_enabled = true
	foco.shadow_bias = 0.15
	foco.shadow_normal_bias = 3.0
	tela3d.add_child(foco)
	foco.look_at_from_position(Vector3(-1.7, 5.3, 4.2), Vector3(0.0, 1.9, 0.0))

	var luar := OmniLight3D.new()
	luar.position = Vector3(-2.6, 3.4, -2.4)
	luar.light_color = Color(0.4, 0.58, 1.0)
	luar.light_energy = 1.6
	luar.omni_range = 5.5
	tela3d.add_child(luar)


## O salão depois do apagão: luar azul, um foco sobre o corpo e o resto na sombra.
## As velas e os focos dos suspeitos vêm de `CenaDoCrime` (ART-23).
func noir_salao() -> void:
	_ambiente.background_color = Color(0.03, 0.02, 0.05)
	_ambiente.ambient_light_color = Color(0.22, 0.22, 0.38)
	_luz.light_color = Color(0.4, 0.52, 0.9)
	_luz.light_energy = 0.16

	var foco := SpotLight3D.new()
	foco.light_color = Color(1.0, 0.9, 0.7)
	foco.light_energy = 3.2
	foco.spot_range = 16.0
	foco.spot_angle = 24.0
	foco.spot_angle_attenuation = 0.5
	foco.spot_attenuation = 0.35
	foco.shadow_enabled = true
	foco.shadow_bias = 0.15
	foco.shadow_normal_bias = 3.0
	tela3d.add_child(foco)
	foco.look_at_from_position(Vector3(-2.5, 8.0, 3.0), Vector3(-0.4, 0.3, 0.3))
