class_name MotorCaso
extends RefCounted
## Regras do interrogatório. Sem cena, rede nem arquivo (ARQ-01).

const INVESTIGACAO := "investigacao"
const ACUSACAO := "acusacao"
const FINAL := "final"
const ANOTADO := "anotado"
const REFUTADO := "refutado"

var fase: String = INVESTIGACAO
var credibilidade: int = 0

var _caso: Dictionary = {}
var _provas: Array[String] = []
var _depoimentos: Dictionary = {}  # id -> ANOTADO ou REFUTADO
var _folego: Dictionary = {}
var _fatos: Dictionary = {}
var _historico: Dictionary = {}
var _reserva: Dictionary = {}  # posição do rodízio por suspeito
var _pares_falhos: Dictionary = {}
var _usos: Dictionary = {}  # id da prova -> depoimentos que ela derrubou
var _atual: String = ""
var _pergunta_pendente: String = ""
var _pendente: bool = false


func carregar(caso: Dictionary) -> void:
	_caso = caso
	fase = INVESTIGACAO
	credibilidade = int(caso["regras"]["credibilidade_max"])
	_provas = []
	_depoimentos = {}
	_folego = {}
	_fatos = {}
	_historico = {}
	_reserva = {}
	_pares_falhos = {}
	_usos = {}
	_atual = ""
	_pergunta_pendente = ""
	_pendente = false
	for s: Dictionary in caso["suspeitos"]:
		var id: String = s["id"]
		_folego[id] = int(caso["regras"]["folego_max"])
		_fatos[id] = [] as Array[String]
		_historico[id] = [] as Array[Dictionary]
		_reserva[id] = 0


# --- Consultas ---

func dados() -> Dictionary:
	return _caso


func suspeito(id: String) -> Dictionary:
	return _por_id("suspeitos", id)


func prova(id: String) -> Dictionary:
	return _por_id("provas", id)


func depoimento(id: String) -> Dictionary:
	return _por_id("depoimentos", id)


func suspeito_atual() -> String:
	return _atual


func pendente() -> bool:
	return _pendente


func provas() -> Array[String]:
	return _provas.duplicate()


func tem_prova(id: String) -> bool:
	return id in _provas


func provas_iniciais_coletadas() -> bool:
	for p: Dictionary in _caso["provas"]:
		if p["inicial"] and not p["id"] in _provas:
			return false
	return true


## ANOTADO, REFUTADO ou "" se ainda não apareceu.
func estado_depoimento(id: String) -> String:
	return _depoimentos.get(id, "")


## Depoimentos anotados ou refutados de um suspeito, na ordem em que surgiram.
func depoimentos_de(id_suspeito: String) -> Array[String]:
	var saida: Array[String] = []
	for id: String in _depoimentos:
		if depoimento(id)["suspeito"] == id_suspeito:
			saida.append(id)
	return saida


func folego(id_suspeito: String) -> int:
	return _folego.get(id_suspeito, 0)


func fatos(id_suspeito: String) -> Array[String]:
	return _fatos.get(id_suspeito, [] as Array[String])


func historico(id_suspeito: String) -> Array[Dictionary]:
	return _historico.get(id_suspeito, [] as Array[Dictionary])


func par_falhou(id_depoimento: String, id_prova: String) -> bool:
	return _pares_falhos.has(id_depoimento + "|" + id_prova)


## Depoimentos que a prova já derrubou. Ela não se gasta: pode derrubar outros.
func derrubados_por(id_prova: String) -> Array[String]:
	var saida: Array[String] = []
	saida.assign(_usos.get(id_prova, []))
	return saida


## Tópicos do suspeito cujo depoimento ainda não foi anotado, na ordem do JSON.
func topicos_abertos(id_suspeito: String) -> Array[Dictionary]:
	var saida: Array[Dictionary] = []
	for t: Dictionary in _caso["topicos"]:
		var d := _depoimento_do_topico(id_suspeito, t["id"])
		if not d.is_empty() and not _depoimentos.has(d["id"]):
			saida.append(t)
	return saida


# --- Ações ---

func coletar_prova(id: String) -> bool:
	var p := prova(id)
	if p.is_empty() or not p["inicial"] or id in _provas:
		return false
	_provas.append(id)
	return true


func entrar(id_suspeito: String) -> Array[Evento]:
	var eventos: Array[Evento] = []
	if not _pode_interrogar() or suspeito(id_suspeito).is_empty():
		return eventos
	_atual = id_suspeito
	for d: Dictionary in _caso["depoimentos"]:
		if d["suspeito"] == id_suspeito and d["gatilho"] == "abertura" \
				and not _depoimentos.has(d["id"]):
			_anotar(d, eventos)
	return eventos


func perguntar(texto: String) -> ResultadoPergunta:
	if not _pode_interrogar() or _atual.is_empty() or texto.strip_edges().is_empty():
		return ResultadoPergunta.new(ResultadoPergunta.Status.RECUSADA)
	var eventos: Array[Evento] = []
	if folego(_atual) <= 0:
		eventos.append(Evento.new(Evento.Tipo.FALA, _atual, "", suspeito(_atual)["recusa"]))
		return ResultadoPergunta.new(ResultadoPergunta.Status.RECUSADA, eventos)
	_mudar_folego(-1, eventos)
	var d := _depoimento_por_palavra(texto)
	if d.is_empty():
		_pendente = true
		_pergunta_pendente = texto
		return ResultadoPergunta.new(ResultadoPergunta.Status.PRECISA_IA, eventos)
	_registrar(texto, d["texto"])
	_anotar(d, eventos)
	_desabafar(eventos)
	return ResultadoPergunta.new(ResultadoPergunta.Status.RESOLVIDA, eventos)


func aplicar_resposta_ia(resposta: RespostaIA) -> Array[Evento]:
	var eventos: Array[Evento] = []
	if not _pendente:
		return eventos
	_pendente = false
	var pergunta := _pergunta_pendente
	_pergunta_pendente = ""

	if resposta.chave_recusada:
		_mudar_folego(1, eventos)
		return eventos

	var d := _depoimento_do_topico(_atual, resposta.topico)
	if not resposta.falhou and not d.is_empty() and not _depoimentos.has(d["id"]):
		_registrar(pergunta, d["texto"])
		_anotar(d, eventos)
	else:
		var fala := resposta.fala
		var emocao := resposta.emocao
		var gesto := resposta.gesto
		if resposta.falhou or resposta.usar_reserva:
			fala = _proxima_reserva(_atual)
			emocao = "neutro"
			gesto = "nenhum"
		var e := Evento.new(Evento.Tipo.FALA, _atual, "", fala)
		e.emocao = emocao
		e.gesto = gesto
		eventos.append(e)
		_registrar(pergunta, fala)

	if resposta.falhou:
		_mudar_folego(1, eventos)
	else:
		_desabafar(eventos)
	return eventos


func confrontar(id_depoimento: String, id_prova: String) -> Array[Evento]:
	var eventos: Array[Evento] = []
	if not _pode_interrogar() or _atual.is_empty():
		return eventos
	var d := depoimento(id_depoimento)
	if d.is_empty() or d["suspeito"] != _atual \
			or estado_depoimento(id_depoimento) != ANOTADO \
			or not tem_prova(id_prova) or par_falhou(id_depoimento, id_prova):
		return eventos

	if not id_prova in d["refutado_por"]:
		_pares_falhos[id_depoimento + "|" + id_prova] = true
		credibilidade -= 1
		eventos.append(Evento.new(Evento.Tipo.FALA, _atual, "", _proxima_reserva(_atual)))
		eventos.append(Evento.new(Evento.Tipo.CREDIBILIDADE, _atual, "", "", credibilidade))
		if credibilidade <= 0:
			fase = ACUSACAO
			eventos.append(Evento.new(Evento.Tipo.FASE, "", ACUSACAO))
		return eventos

	var reacao: Dictionary = d["ao_refutar"]
	_depoimentos[id_depoimento] = REFUTADO
	_usos[id_prova] = derrubados_por(id_prova) + [id_depoimento]
	eventos.append(Evento.new(Evento.Tipo.REFUTADO, _atual, id_depoimento, reacao["fato"]))
	var fala := Evento.new(Evento.Tipo.FALA, _atual, "", reacao["fala"])
	fala.emocao = reacao["emocao"]
	fala.gesto = reacao["gesto"]
	eventos.append(fala)
	_fatos[_atual].append(reacao["fato"])
	for id: String in reacao["libera_provas"]:
		if not id in _provas:
			_provas.append(id)
			eventos.append(Evento.new(Evento.Tipo.PROVA_LIBERADA, _atual, id, prova(id)["nome"]))
	for id: String in reacao["libera_depoimentos"]:
		if not _depoimentos.has(id):
			_anotar(depoimento(id), eventos)
	_mudar_folego(int(_caso["regras"]["folego_por_acerto"]), eventos)
	return eventos


## Devolve perfeito, bom, fraco ou errado. Devolve "" se a acusação for inválida.
func acusar(id_suspeito: String, escolhas: Dictionary) -> String:
	if fase == FINAL or _pendente or not provas_iniciais_coletadas() \
			or suspeito(id_suspeito).is_empty():
		return ""
	var acusacao: Dictionary = _caso["acusacao"]
	var categorias: Dictionary = acusacao["categorias"]
	var certas := 0
	for categoria: String in escolhas:
		var id: String = escolhas[categoria]
		if not categorias.has(categoria) or (not id.is_empty() and not tem_prova(id)):
			return ""
		if id in categorias[categoria]:
			certas += 1
	fase = FINAL
	if id_suspeito != acusacao["culpado"]:
		return "errado"
	if certas == categorias.size():
		return "perfeito"
	if certas >= int(acusacao["minimo_para_condenar"]):
		return "bom"
	return "fraco"


# --- Internos ---

func _pode_interrogar() -> bool:
	return fase == INVESTIGACAO and not _pendente and provas_iniciais_coletadas()


func _por_id(grupo: String, id: String) -> Dictionary:
	for item: Dictionary in _caso[grupo]:
		if item["id"] == id:
			return item
	return {}


func _depoimento_do_topico(id_suspeito: String, id_topico: String) -> Dictionary:
	for d: Dictionary in _caso["depoimentos"]:
		if d["suspeito"] == id_suspeito and d.get("topico", "") == id_topico \
				and d["gatilho"] == "topico":
			return d
	return {}


func _depoimento_por_palavra(texto: String) -> Dictionary:
	var frase := " %s " % Texto.normalizar(texto)
	for t in topicos_abertos(_atual):
		for palavra: String in t["palavras_chave"]:
			if frase.contains(" %s " % Texto.normalizar(palavra)):
				return _depoimento_do_topico(_atual, t["id"])
	return {}


func _anotar(d: Dictionary, eventos: Array[Evento]) -> void:
	_depoimentos[d["id"]] = ANOTADO
	eventos.append(Evento.new(Evento.Tipo.FALA, d["suspeito"], d["id"], d["texto"]))
	eventos.append(Evento.new(Evento.Tipo.ANOTADO, d["suspeito"], d["id"], d["texto"]))


## Com fôlego 0, o que faltava dos tópicos sai de uma vez (INT-08).
func _desabafar(eventos: Array[Evento]) -> void:
	if folego(_atual) > 0:
		return
	for t in topicos_abertos(_atual):
		_anotar(_depoimento_do_topico(_atual, t["id"]), eventos)


func _mudar_folego(delta: int, eventos: Array[Evento]) -> void:
	_folego[_atual] = clampi(folego(_atual) + delta, 0, int(_caso["regras"]["folego_max"]))
	eventos.append(Evento.new(Evento.Tipo.FOLEGO, _atual, "", "", folego(_atual)))


func _proxima_reserva(id_suspeito: String) -> String:
	var reservas: Array = suspeito(id_suspeito)["reservas"]
	var i: int = _reserva[id_suspeito]
	_reserva[id_suspeito] = i + 1
	return reservas[i % reservas.size()]


func _registrar(pergunta: String, resposta: String) -> void:
	_historico[_atual].append({"pergunta": pergunta, "resposta": resposta})
