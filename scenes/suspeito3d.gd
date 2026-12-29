class_name Suspeito3D
extends Node3D
## Modelo de um suspeito. Sem modelo ainda, um cubo ocupa o lugar.

const PASTA := "res://assets/models/%s.glb"
const EM_LACO: Array[String] = ["parado", "falando", "falando2", "falando3", "pensando", "esgotado"]
const TEMPO_DE_FALA := 2.5
## Atlas do rosto: 4 colunas por 2 linhas (ART-06).
const COLUNAS := 4
## Sem gesto, a emoção escolhe a reação do corpo, alternando a cada fala (ART-07).
const REACOES_DA_EMOCAO := {
	"neutro": ["falando", "falando2", "falando3"],
	"feliz": ["rir", "comemorar"],
	"triste": ["chorar", "debrucar"],
	"bravo": ["apontar", "pular", "bater_mesa"],
	"nervoso": ["tremer", "esconder", "suar"],
	"chocado": ["assustar", "recuar"],
	"desconfiado": ["cruzar_bracos", "apontar"],
	"ofendido": ["negar", "pular"],
}
## Quanto cada emoção acelera a respiração, de 0 a 1 (ART-14).
const TENSAO_DA_EMOCAO := {
	"neutro": 0.1, "feliz": 0.15, "triste": 0.35, "desconfiado": 0.45,
	"ofendido": 0.6, "bravo": 0.75, "nervoso": 0.85, "chocado": 1.0,
}
## Respirações por segundo e quanto o tronco incha, do calmo ao tenso.
const RITMO := Vector2(0.25, 1.4)
const FUNDO_DO_FOLEGO := Vector2(0.015, 0.06)
## Segundos parado até o tique do personagem (leque, luva, soluço).
const ESPERA_DO_TIQUE := 7.0

var id: String = ""
var emocao: String = "neutro"
var animacao: String = "parado"
var rosto: ShaderMaterial
var player: AnimationPlayer
## Cansaço do interrogatório, de 0 a 1. A tela informa.
var desgaste: float = 0.0
## Sem fôlego, o repouso vira a animação "esgotado" (ART-19).
var esgotado: bool = false

var suor: CPUParticles3D

var _tronco: Node3D
var _objetos_de_pensar: Array[Node] = []
var _fase: float = 0.0

var _vezes: Dictionary = {}  # emoção -> quantas reações já houve
var _cubo: MeshInstance3D
var _fala_restante: float = 0.0
var _ate_o_tique: float = ESPERA_DO_TIQUE


func mostrar(p_id: String) -> void:
	if p_id == id:
		return
	id = p_id
	rosto = null
	player = null
	desgaste = 0.0
	esgotado = false
	_tronco = null
	suor = null
	_objetos_de_pensar = []
	_cubo = null
	_fala_restante = 0.0
	_vezes = {}
	for filho in get_children():
		remove_child(filho)
		filho.queue_free()
	var caminho := PASTA % id
	if ResourceLoader.exists(caminho):
		var modelo: Node = (load(caminho) as PackedScene).instantiate()
		add_child(modelo)
		rosto = vestir(modelo)
		player = modelo.find_child("AnimationPlayer", true, false)
		for nome in EM_LACO:
			if player.has_animation(nome):
				player.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
		_tronco = modelo.find_child("Tronco", true, false)
		suor = Particulas.suor()
		add_child(suor)
		_objetos_de_pensar = modelo.find_children("Pensar_*", "Node3D", true, false)
		# Depois de a animação escrever a pose, a respiração entra por cima.
		player.mixer_applied.connect(_respirar)
		player.animation_finished.connect(func(_nome: StringName) -> void: animar("parado"))
	else:
		_cubo = MeshInstance3D.new()
		_cubo.mesh = BoxMesh.new()
		_cubo.material_override = Ps1.material(null)
		_cubo.position.y = 1.8
		_cubo.rotation.x = 0.4
		add_child(_cubo)
	definir_emocao("neutro")
	animar("parado")


func definir_emocao(nome: String) -> void:
	var i := maxi(0, LeitorResposta.EMOCOES.find(nome))
	emocao = LeitorResposta.EMOCOES[i]
	if rosto != null:
		rosto.set_shader_parameter("uv_deslocamento",
			Vector2(0.25 * (i % COLUNAS), 0.5 * floorf(i / float(COLUNAS))))


func esgotar(valor: bool) -> void:
	if valor == esgotado:
		return
	esgotado = valor
	if animacao in ["parado", "tique", "esgotado"]:
		animar("parado")


## Animação ausente cai em "parado" (ART-07).
func animar(nome: String) -> void:
	if nome == "parado" and esgotado:
		nome = "esgotado"
	_fala_restante = TEMPO_DE_FALA if nome.begins_with("falando") else 0.0
	animacao = nome
	_ate_o_tique = ESPERA_DO_TIQUE
	if player == null:
		return
	if not player.has_animation(nome):
		animacao = "esgotado" if esgotado else "parado"
	for objeto in _objetos_de_pensar:
		objeto.visible = animacao == "pensando"
	player.play(animacao, 0.3)


func tensao() -> float:
	return clampf(maxf(TENSAO_DA_EMOCAO[emocao], desgaste), 0.0, 1.0)


func _respirar() -> void:
	if _tronco == null:
		return
	var ar := sin(_fase * TAU) * lerpf(FUNDO_DO_FOLEGO.x, FUNDO_DO_FOLEGO.y, tensao())
	_tronco.scale *= Vector3(1.0 + ar * 0.5, 1.0 + ar, 1.0 + ar)


## Reação a uma fala: o gesto pedido, o da emoção, ou só mexer a boca e os braços.
func reagir(p_emocao: String, gesto: String) -> void:
	definir_emocao(p_emocao)
	if gesto != "nenhum":
		animar(gesto)
		return
	var opcoes: Array = REACOES_DA_EMOCAO[emocao]
	var vez: int = _vezes.get(emocao, 0)
	_vezes[emocao] = vez + 1
	animar(opcoes[vez % opcoes.size()])


func _process(delta: float) -> void:
	_fase = fmod(_fase + delta * lerpf(RITMO.x, RITMO.y, tensao()), 1.0)
	if suor != null:
		suor.emitting = tensao() >= 0.7
	if _cubo != null:
		_cubo.rotate_y(delta * (4.0 if animacao == "pensando" else 0.6))
	if animacao == "parado" and player != null:
		_ate_o_tique -= delta
		if _ate_o_tique <= 0.0:
			animar("tique")
	if _fala_restante > 0.0:
		_fala_restante -= delta
		if _fala_restante <= 0.0:
			animar("parado")


## Troca os materiais importados pelo shader PS1. Devolve o material do rosto, se houver.
static func vestir(modelo: Node) -> ShaderMaterial:
	var achado: ShaderMaterial = null
	for no in modelo.find_children("*", "MeshInstance3D", true, false):
		var malha := no as MeshInstance3D
		for i in malha.mesh.get_surface_count():
			var original := malha.mesh.surface_get_material(i) as BaseMaterial3D
			# Só o rosto e o que brilha mudam de material depois: esses são próprios.
			var material: ShaderMaterial
			if original.resource_name == "rosto":
				material = Ps1.material(original.albedo_texture)
				achado = material
			elif original.resource_name == "brilho":
				material = Ps1.material(original.albedo_texture)
				material.set_shader_parameter("brilho", 1.0)
			else:
				material = Ps1.compartilhado(original.albedo_texture)
			malha.set_surface_override_material(i, material)
	return achado
