class_name CenaDoCrime
extends RefCounted
## O salão do crime, comum ao título e ao salão: o modelo, os investigados sentados
## nos cantos, os candelabros e os enfeites (ART-12, ART-20, ART-22, ART-23).

const CENA := "res://assets/models/cena_do_crime.glb"
const CADEIRA := "res://assets/models/cadeira_festa.glb"
const GARCOM := "res://assets/models/garcom.glb"
## Ao fundo, ao lado da porta da despensa. É figurante: não se interroga.
const ONDE_O_GARCOM := Vector3(-1.75, 0.0, -4.5)
const ESCALA_DO_SUSPEITO := 0.72
## A cadeira foi modelada para quem senta na escala 0,7.
const ESCALA_DA_CADEIRA := ESCALA_DO_SUSPEITO / 0.7
## Um canto para cada um, na ordem do caso: fundo à esquerda, fundo à direita e
## frente à direita. O quarto fica de reserva.
const CANTOS: Array[Vector3] = [Vector3(-5.0, 0.0, -1.7), Vector3(5.3, 0.0, -2.9),
	Vector3(4.5, 0.0, 1.4), Vector3(-4.7, 0.0, 1.0)]
const CANDELABROS: Array[Vector3] = [Vector3(-3.3, 0.0, -0.9), Vector3(3.4, 0.0, -0.9),
	Vector3(-6.2, 0.0, -3.4), Vector3(6.2, 0.0, -3.4)]
const COR_DA_VELA := Color(1.0, 0.62, 0.28)


static func montar(mundo: Node, suspeitos: Array) -> void:
	var cena: Node = (load(CENA) as PackedScene).instantiate()
	Suspeito3D.vestir(cena)
	mundo.add_child(cena)
	for i in mini(suspeitos.size(), CANTOS.size()):
		_sentar(mundo, suspeitos[i]["id"], CANTOS[i])
	for onde: Vector3 in CANDELABROS:
		Enfeites.candelabro(mundo, onde)
		var luz := OmniLight3D.new()
		luz.position = onde + Vector3(0.0, 1.8, 0.35)
		luz.light_color = COR_DA_VELA
		luz.light_energy = 1.5
		luz.omni_range = 3.6
		mundo.add_child(luz)
	_garcom(mundo)
	Enfeites.salao(mundo)


static func _garcom(mundo: Node) -> void:
	var garcom: Node3D = (load(GARCOM) as PackedScene).instantiate()
	Suspeito3D.vestir(garcom)
	garcom.name = "Garcom"
	garcom.position = ONDE_O_GARCOM
	garcom.rotation.y = 0.2
	garcom.scale = Vector3.ONE * 0.76
	mundo.add_child(garcom)

	var foco := SpotLight3D.new()
	foco.light_color = Color(0.85, 0.88, 1.0)
	foco.light_energy = 1.8
	foco.spot_range = 9.0
	foco.spot_angle = 16.0
	foco.spot_angle_attenuation = 0.5
	foco.spot_attenuation = 0.4
	mundo.add_child(foco)
	foco.look_at_from_position(ONDE_O_GARCOM + Vector3(0.6, 6.0, 2.8),
		ONDE_O_GARCOM + Vector3(0.0, 1.5, 0.0))


## Na cadeira, virado um pouco para o corpo, sob um foco só seu.
static func _sentar(mundo: Node, id: String, onde: Vector3) -> void:
	var giro := atan2(-onde.x, -onde.z + 3.5) * 0.7

	var cadeira: Node3D = (load(CADEIRA) as PackedScene).instantiate()
	Suspeito3D.vestir(cadeira)
	cadeira.position = onde
	cadeira.rotation.y = giro
	cadeira.scale = Vector3.ONE * ESCALA_DA_CADEIRA
	mundo.add_child(cadeira)

	var suspeito := Suspeito3D.new()
	suspeito.position = onde
	suspeito.rotation.y = giro
	suspeito.scale = Vector3.ONE * ESCALA_DO_SUSPEITO
	mundo.add_child(suspeito)
	suspeito.mostrar(id)
	suspeito.definir_emocao("desconfiado")

	var foco := SpotLight3D.new()
	foco.light_color = Color(0.85, 0.88, 1.0)
	foco.light_energy = 2.2
	foco.spot_range = 9.0
	foco.spot_angle = 17.0
	foco.spot_angle_attenuation = 0.5
	foco.spot_attenuation = 0.4
	mundo.add_child(foco)
	foco.look_at_from_position(onde + Vector3(-onde.x * 0.15, 6.0, 2.6), onde + Vector3(0, 1.2, 0))
