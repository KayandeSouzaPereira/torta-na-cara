class_name Enfeites
extends Sprite3D
## Desenhos chapados que sempre olham para a câmera (ART-22). As posições estão em
## coordenadas do Godot: x, altura, profundidade.

const PASTA := "res://assets/sprites/%s.png"
const GRUPO := "enfeites"

var quadros_por_segundo: float = 0.0
## Quanto sobe e desce.
var flutua: float = 0.0

var _base: Vector3
var _tempo: float = 0.0


## Um desenho de `altura` unidades com o centro em `onde`. `em_pe` só gira no eixo Y.
static func novo(pai: Node, nome: String, onde: Vector3, altura: float, quadros: int = 1,
		em_pe: bool = false) -> Enfeites:
	var e := Enfeites.new()
	e.name = "%s%d" % [nome, pai.get_child_count()]
	e.texture = load(PASTA % nome)
	e.hframes = quadros
	e.pixel_size = altura / e.texture.get_height()
	e.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	e.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y if em_pe else BaseMaterial3D.BILLBOARD_ENABLED
	e.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	e.position = onde
	e._base = onde
	e._tempo = fmod(onde.x * 1.7 + onde.z * 0.9 + 20.0, TAU)  # ninguém no mesmo passo
	e.add_to_group(GRUPO)
	pai.add_child(e)
	return e


func _process(delta: float) -> void:
	_tempo += delta
	if hframes > 1:
		frame = int(_tempo * quadros_por_segundo) % hframes
	position = _base + Vector3(0.0, sin(_tempo * 1.6) * flutua, 0.0)


func _animar(quadros: float, sobe: float = 0.0) -> void:
	quadros_por_segundo = quadros
	flutua = sobe


## Um candelabro de chão, de pé sobre o ponto dado.
static func candelabro(pai: Node, onde: Vector3) -> void:
	var e := novo(pai, "candelabro", onde + Vector3(0.0, 1.25, 0.0), 2.5, 4, true)
	e._animar(7.0)


## A festa do Barão: velas, balões, plantas e flores.
static func salao(pai: Node) -> void:
	for i in 8:  # velas do lustre
		var a := TAU * i / 8.0
		novo(pai, "chama", Vector3(0.95 * cos(a), 6.05, -3.6 - 0.95 * sin(a)), 0.34, 4)._animar(9.0)
	for mesa: float in [-4.0, 4.0]:
		novo(pai, "chama", Vector3(mesa + 0.28, 2.75, -3.4), 0.30, 4)._animar(8.0)
	for balao: Array in [["balao_verde", -6.0, 3.7, -4.6], ["balao_vermelho", -5.2, 4.3, -5.2],
			["balao_ouro", 5.7, 4.1, -4.8], ["balao_vermelho", 6.5, 3.4, -5.3],
			["balao_ouro", -6.7, 3.1, -5.0], ["balao_verde", 4.9, 4.5, -5.4]]:
		var b := novo(pai, balao[0], Vector3(balao[1], balao[2], balao[3]), 2.2)
		b._animar(0.0, 0.14)
		b.modulate = Color(0.55, 0.55, 0.7)  # desenho não recebe luz: já vem na penumbra
	for x: float in [-6.9, 6.9]:
		var planta := novo(pai, "palmeira", Vector3(x, 1.3, -1.0), 2.6, 1, true)
		planta.modulate = Color(0.45, 0.45, 0.62)
	for mesa: Vector3 in [Vector3(-6.6, 1.2, -0.2), Vector3(6.7, 1.2, -0.4)]:
		novo(pai, "flores", mesa, 0.7, 1, true).modulate = Color(0.6, 0.55, 0.65)


## Na sala de interrogatório: uma planta esquecida no canto.
static func sala(pai: Node) -> void:
	var planta := novo(pai, "palmeira", Vector3(3.3, 1.2, -3.2), 2.4, 1, true)
	planta.modulate = Color(0.5, 0.5, 0.65)  # o desenho não recebe luz: já vem na penumbra
