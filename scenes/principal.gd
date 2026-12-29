extends Control
## Troca de telas. As telas da partida ficam vivas até a partida acabar.

const Configuracao := preload("res://scenes/configuracao.gd")
const CENAS := {
	"titulo": "res://scenes/titulo.tscn",
	"salao": "res://scenes/salao.tscn",
	"interrogatorio": "res://scenes/interrogatorio.tscn",
	"acusacao": "res://scenes/acusacao.tscn",
	"final": "res://scenes/final.tscn",
}

var partida: Tela.PartidaJogo
var telas: Dictionary = {}
var atual: Control
var aviso_modelo: AvisoModelo


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Estilo.tema()
	if partida == null:
		partida = get_node("/root/Partida")
	partida.config.aplicar()
	add_child(Sons.new())
	aviso_modelo = AvisoModelo.new(partida)
	add_child(aviso_modelo)
	ir("titulo")


func ir(destino: String) -> void:
	match destino.get_slice(":", 0):
		"jogar":
			_descartar()
			partida.nova()
			partida.aquecer()
			ir("salao")
		"titulo":
			_descartar()
			partida.nova()  # relê a configuração, que pode ter mudado
			partida.aquecer()  # IA-17
			_mostrar(_criar("titulo"))
		"configuracao":
			var tela: Configuracao = load("res://scenes/configuracao.tscn").instantiate()
			tela.config = partida.config
			tela.fechada.connect(func() -> void: ir.call_deferred("titulo"))
			telas["configuracao"] = tela
			add_child(tela)
			_mostrar(tela)
		"final":
			Sons.tocar("vitoria" if destino.get_slice(":", 1) in ["perfeito", "bom"] else "derrota")
			_mostrar(_criar("final", destino.get_slice(":", 1)))
		_:
			if not telas.has(destino):
				_criar(destino)
			else:
				telas[destino].atualizar()
			_mostrar(telas[destino])


func _criar(nome: String, resultado: String = "") -> Tela:
	var tela: Tela = load(CENAS[nome]).instantiate()
	tela.partida = partida
	if not resultado.is_empty():
		tela.set("resultado", resultado)
	tela.ir.connect(ir)
	telas[nome] = tela
	add_child(tela)
	return tela


func _mostrar(tela: Control) -> void:
	for outra: Control in telas.values():
		outra.visible = outra == tela
	atual = tela
	aviso_modelo.move_to_front()


func _descartar() -> void:
	for tela: Control in telas.values():
		if tela is Tela:
			# Desliga os sinais da partida antes de a tela sair de cena.
			for sinal: Signal in [partida.eventos, partida.ocupado_mudou, partida.aviso]:
				for ligacao: Dictionary in sinal.get_connections():
					sinal.disconnect(ligacao["callable"])
		remove_child(tela)
		tela.queue_free()
	telas = {}
