extends Node
## Autoload. Único lugar que liga o motor à IA (ARQ-03). A interface chama as
## funções daqui e escuta os sinais (ARQ-02).

signal eventos(lista: Array[Evento])
## Verdadeiro enquanto a IA responde (INT-07).
signal ocupado_mudou(ocupado: bool)
signal aviso(texto: String)

const CASO := "res://data/cases/torta_na_cara.json"
const CHAVE_RECUSADA := "Chave recusada. Confira nas configurações."

var config: Config
var motor: MotorCaso
var servico: ServicoIA
## Muda a cada partida ou volta ao título, para descartar respostas velhas (ARQ-05).
var sessao: int = 0


func _ready() -> void:
	if config == null:
		config = Config.new()
		config.carregar()
	nova()


func nova(provedor: ProvedorIA = null) -> void:
	sessao += 1
	motor = MotorCaso.new()
	motor.carregar(JSON.parse_string(FileAccess.get_file_as_string(CASO)))
	if provedor == null:
		provedor = config.criar_provedor(self)
		# Uma carga em andamento continua valendo na partida nova (IA-17).
		if servico != null and servico.provedor.aquecendo and provedor.igual_a(servico.provedor):
			provedor = servico.provedor
	servico = ServicoIA.new(provedor)


## Sem await: o jogo segue enquanto o modelo carrega (IA-17).
func aquecer() -> void:
	servico.provedor.aquecer()


func encerrar() -> void:
	sessao += 1


func coletar_prova(id: String) -> bool:
	return motor.coletar_prova(id)


func entrar(suspeito: String) -> void:
	_emitir(motor.entrar(suspeito))


func confrontar(depoimento: String, prova: String) -> void:
	_emitir(motor.confrontar(depoimento, prova))


func acusar(suspeito: String, provas: Dictionary) -> String:
	return motor.acusar(suspeito, provas)


func perguntar(texto: String) -> void:
	var resultado := motor.perguntar(texto)
	_emitir(resultado.eventos)
	if resultado.status != ResultadoPergunta.Status.PRECISA_IA:
		return
	var minha_sessao := sessao
	var meu_motor := motor
	ocupado_mudou.emit(true)
	var resposta: RespostaIA = await servico.responder(meu_motor, texto)
	if minha_sessao != sessao:
		return
	var novos := meu_motor.aplicar_resposta_ia(resposta)
	ocupado_mudou.emit(false)
	_emitir(novos)
	if resposta.chave_recusada:
		aviso.emit(CHAVE_RECUSADA)


func _emitir(lista: Array[Evento]) -> void:
	if not lista.is_empty():
		eventos.emit(lista)
