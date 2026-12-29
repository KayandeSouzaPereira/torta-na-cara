class_name LeitorResposta
extends RefCounted
## Lê e valida o JSON devolvido pelo modelo (IA-10, IA-11, IA-13).

const LIMITE := 240
const EMOCOES: Array[String] = [
	"neutro", "feliz", "bravo", "triste", "nervoso", "chocado", "desconfiado", "ofendido"]
const GESTOS: Array[String] = [
	"nenhum", "suar", "bater_mesa", "desmaiar", "derrubar_garfos", "dar_de_ombros",
	"rir", "chorar", "negar", "apontar", "assustar", "cruzar_bracos",
	"pular", "esconder", "debrucar", "comemorar", "tremer", "recuar"]
## Sobre o texto já normalizado (sem acento, minúsculas, sem pontuação).
const CONFISSOES: Array[String] = [
	"\\beu (mesmo |mesma |que |quem )?(o |ele |lhe )?(matei|assassinei)\\b",
	"\\b(fui|foi) eu (que |quem )?(o |ele |lhe )?(matei|matou|assassinei|assassinou)\\b",
	"(?<!nao )\\b(matei|assassinei) (o barao|ele|meu marido)\\b",
]


## Devolve null se não der para ler.
static func ler(texto: String, topicos_oferecidos: Array[String]) -> RespostaIA:
	var inicio := texto.find("{")
	var fim := texto.rfind("}")
	if inicio < 0 or fim < inicio:
		return null
	var json := JSON.new()
	if json.parse(texto.substr(inicio, fim - inicio + 1)) != OK or not json.data is Dictionary:
		return null
	var dados: Dictionary = json.data
	if not dados.get("fala") is String:
		return null
	var fala := limpar(dados["fala"])
	if fala.is_empty():
		return null

	var r := RespostaIA.new()
	r.usar_reserva = confessa(fala)
	r.fala = cortar(fala)
	r.emocao = _da_lista(dados.get("emocao"), EMOCOES, "neutro")
	r.gesto = _da_lista(dados.get("gesto"), GESTOS, "nenhum")
	r.topico = _da_lista(dados.get("topico"), topicos_oferecidos, "")
	return r


## Tira o que o modelo às vezes mistura na fala: marcações e asteriscos (IA-10).
static func limpar(fala: String) -> String:
	for troca: Array in [["<(gesto|emocao)>[^<]*</(gesto|emocao)>", " "], ["<[^<>]*>", " "],
			["\\*", ""], ["\\s{2,}", " "]]:
		fala = RegEx.create_from_string(troca[0]).sub(fala, troca[1], true)
	return fala.strip_edges()


static func cortar(fala: String) -> String:
	if fala.length() <= LIMITE:
		return fala
	var corte := fala.left(LIMITE)
	var fim := -1
	for sinal in [".", "!", "?", "…"]:
		fim = maxi(fim, corte.rfind(sinal))
	return corte.left(fim + 1) if fim >= 0 else corte


static func confessa(fala: String) -> bool:
	var texto := Texto.normalizar(fala)
	for padrao in CONFISSOES:
		if RegEx.create_from_string(padrao).search(texto) != null:
			return true
	return false


static func _da_lista(valor: Variant, lista: Array[String], padrao: String) -> String:
	if valor is String and valor in lista:
		return valor
	return padrao
