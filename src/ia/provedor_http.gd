class_name ProvedorHTTP
extends ProvedorIA
## Chat completions compatível com OpenAI (IA-02, IA-03). Nada aqui vai para log (IA-05).

const MAX_TOKENS := 200
const TEMPERATURA := 0.8
const TEMPO_MAXIMO := 30.0
const TEMPO_AQUECIMENTO := 180.0
const OPCIONAIS: Array[String] = ["temperature", "max_tokens"]

signal aquecido

var tempo_maximo: float = TEMPO_MAXIMO
var tempo_aquecimento: float = TEMPO_AQUECIMENTO

var _no: Node
var _base_url: String
var _modelo: String
var _chave: String


func _init(no: Node, base_url: String, modelo: String, chave: String) -> void:
	_no = no
	_base_url = base_url
	_modelo = modelo
	_chave = chave


func igual_a(outro: ProvedorIA) -> bool:
	var http := outro as ProvedorHTTP
	return http != null and http._base_url == _base_url \
		and http._modelo == _modelo and http._chave == _chave


## Só na própria máquina: em serviço remoto o pedido extra gastaria cota.
func aquecer() -> void:
	if aquecendo or not Config.url_local(_base_url):
		return
	var _vivo := self  # A partida pode trocar de provedor no meio da espera.
	aquecendo = true
	var resposta: Array = await _enviar({
		"model": _modelo, "messages": [{"role": "user", "content": "ok"}], "max_tokens": 1,
	}, tempo_aquecimento)
	carregou = resposta[0] == HTTPRequest.RESULT_SUCCESS and resposta[1] == 200
	aquecendo = false
	aquecido.emit()


func gerar(mensagens: Array[Dictionary]) -> ProvedorIA.Retorno:
	# O tempo máximo da pergunta só começa a contar com o modelo carregado.
	if aquecendo:
		await aquecido
	var corpo := {
		"model": _modelo, "messages": mensagens,
		"max_tokens": MAX_TOKENS, "temperature": TEMPERATURA,
	}
	var resposta: Array = await _enviar(corpo, tempo_maximo)
	# Parâmetro opcional recusado: tira e repete uma vez (IA-03).
	if resposta[0] == HTTPRequest.RESULT_SUCCESS and resposta[1] in [400, 422]:
		var erro: String = (resposta[3] as PackedByteArray).get_string_from_utf8()
		var removeu := false
		for nome in OPCIONAIS:
			if erro.contains(nome):
				corpo.erase(nome)
				removeu = true
		if removeu:
			resposta = await _enviar(corpo, tempo_maximo)
	return _interpretar(resposta)


## [resultado, código HTTP, cabeçalhos, corpo]
func _enviar(corpo: Dictionary, tempo: float) -> Array:
	var falha := [HTTPRequest.RESULT_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray()]
	if not Config.url_permitida(_base_url) or not _no.is_inside_tree():
		return falha
	var cabecalhos: PackedStringArray = ["Content-Type: application/json"]
	if not _chave.is_empty():
		# Quebra de linha na chave viraria outro cabeçalho.
		if _chave.contains("\n") or _chave.contains("\r"):
			return falha
		cabecalhos.append("Authorization: Bearer " + _chave)
	var pedido := HTTPRequest.new()
	pedido.timeout = tempo
	# Sem redirecionamento, para a chave não seguir para outro endereço.
	pedido.max_redirects = 0
	_no.add_child(pedido)
	if pedido.request(endereco(_base_url), cabecalhos,
			HTTPClient.METHOD_POST, JSON.stringify(corpo)) != OK:
		pedido.queue_free()
		return falha
	var resposta: Array = await pedido.request_completed
	pedido.queue_free()
	return resposta


## No Windows o Godot leva cerca de 30 s para alcançar "localhost" quando o servidor
## só escuta em IPv4, o que estoura o tempo máximo. Por isso o nome vira 127.0.0.1.
static func endereco(base_url: String) -> String:
	var url := base_url.trim_suffix("/") + "/chat/completions"
	return RegEx.create_from_string("^(https?://)(?i:localhost)(?=[:/])").sub(url, "${1}127.0.0.1")


func _interpretar(resposta: Array) -> ProvedorIA.Retorno:
	var r := ProvedorIA.Retorno.new()
	var resultado: int = resposta[0]
	var codigo: int = resposta[1]
	if resultado == HTTPRequest.RESULT_TIMEOUT:
		r.erro = ProvedorIA.Erro.TEMPO
	elif resultado != HTTPRequest.RESULT_SUCCESS:
		r.erro = ProvedorIA.Erro.REDE
	elif codigo in [401, 403]:
		r.erro = ProvedorIA.Erro.CHAVE
	elif codigo != 200:
		r.erro = ProvedorIA.Erro.SERVICO
	else:
		r.texto = _conteudo((resposta[3] as PackedByteArray).get_string_from_utf8())
		if r.texto.is_empty():
			r.erro = ProvedorIA.Erro.SERVICO
	return r


static func _conteudo(corpo: String) -> String:
	var json := JSON.new()
	if json.parse(corpo) != OK or not json.data is Dictionary:
		return ""
	var escolhas: Variant = json.data.get("choices")
	if not escolhas is Array or escolhas.is_empty() or not escolhas[0] is Dictionary:
		return ""
	var mensagem: Variant = escolhas[0].get("message")
	if not mensagem is Dictionary or not mensagem.get("content") is String:
		return ""
	return mensagem["content"]
