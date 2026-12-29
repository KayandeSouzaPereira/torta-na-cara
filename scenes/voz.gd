class_name Voz
extends AudioStreamPlayer
## "Blá-blá" de sílabas enquanto o suspeito fala (ART-17). O som é sintetizado aqui,
## sem arquivo de áudio. O timbre de cada um vem do campo `voz` do caso.

const TAXA := 22050
const DURACAO := 0.11
const MAXIMO_DE_SILABAS := 28
## Intervalo dos soluços sem parar, no compasso da animação.
const COMPASSO_DO_SOLUCO := 0.9
## Formantes (Hz) de a, e, i, o, u.
const VOGAIS: Array[Vector2] = [Vector2(750, 1300), Vector2(500, 1800),
	Vector2(320, 2200), Vector2(520, 950), Vector2(350, 750)]
## Quanto a emoção muda (tom, pressa).
const HUMOR := {
	"neutro": Vector2(1.0, 1.0), "feliz": Vector2(1.12, 1.1), "bravo": Vector2(0.94, 1.2),
	"triste": Vector2(0.88, 0.72), "nervoso": Vector2(1.1, 1.35), "chocado": Vector2(1.25, 1.1),
	"desconfiado": Vector2(0.95, 0.85), "ofendido": Vector2(1.08, 1.05),
}

## Desligada em Configuração > Áudio.
static var ligada: bool = true
static var _guardadas: Dictionary = {}  # parâmetros -> sílabas prontas

## O que falta dizer: true é uma sílaba, false uma pausa.
var fila: Array[bool] = []
var tom: float = 1.0
var passo: float = 0.12

var _silabas: Array = []
var _soluco: AudioStreamWAV
var _chance_de_soluco: float = 0.0
var _espera: float = 0.0
var _sem_parar: bool = false
var _ate_o_hic: float = 0.0
var _pergunta: bool = false


func falar(texto: String, parametros: Dictionary, emocao: String) -> void:
	if not ligada:
		return
	var humor: Vector2 = HUMOR.get(emocao, Vector2.ONE)
	tom = humor.x
	passo = 1.0 / (float(parametros.get("ritmo", 8.0)) * humor.y)
	_silabas = silabas(parametros)
	_chance_de_soluco = float(parametros.get("soluco", 0.0))
	# Nervoso, quem soluça soluça mais.
	if emocao == "nervoso":
		_chance_de_soluco *= 2.5
	if _chance_de_soluco > 0.0:
		_soluco = _hic(float(parametros.get("tom", 200.0)))
	_pergunta = texto.strip_edges().ends_with("?")
	fila = roteiro(texto)
	_espera = 0.0
	volume_db = -5.0 if emocao in ["bravo", "chocado"] else -10.0


## Liga o soluço contínuo se a voz for de quem soluça; vazio desliga.
func soluco_sem_parar(parametros: Dictionary) -> void:
	var liga := ligada and float(parametros.get("soluco", 0.0)) > 0.0
	if liga and not _sem_parar:
		_soluco = _hic(float(parametros.get("tom", 200.0)))
		_ate_o_hic = 0.0
	_sem_parar = liga


func calar() -> void:
	_sem_parar = false
	fila = []
	stop()


func _process(delta: float) -> void:
	if fila.is_empty():
		if _sem_parar:
			_ate_o_hic -= delta
			if _ate_o_hic <= 0.0:
				_ate_o_hic = COMPASSO_DO_SOLUCO
				stream = _soluco
				pitch_scale = 1.0
				play()
		return
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = passo
	if not fila.pop_front():
		return
	if randf() < _chance_de_soluco:
		stream = _soluco
		pitch_scale = 1.0
		_espera = passo * 2.0
	else:
		stream = _silabas.pick_random()
		# Pergunta sobe no fim; o resto cai.
		var fim := 1.0
		if fila.size() < 3:
			fim = 1.18 if _pergunta else 0.9
		pitch_scale = tom * fim * randf_range(0.93, 1.07)
	play()


## Uma batida por grupo de vogais, com pausa onde a frase respira.
static func roteiro(texto: String) -> Array[bool]:
	var saida: Array[bool] = []
	var batidas := 0
	var vogais := RegEx.create_from_string("(?i)[aeiouáàâãéêíóôõú]+")
	for palavra in texto.split(" ", false):
		for i in maxi(1, vogais.search_all(palavra).size()):
			saida.append(true)
			batidas += 1
		if palavra[-1] in [",", ".", "!", "?", ";", ":"]:
			saida.append_array([false, false])
		if batidas >= MAXIMO_DE_SILABAS:
			break
	return saida


static func silabas(parametros: Dictionary) -> Array:
	var chave := str(parametros)
	if not _guardadas.has(chave):
		var prontas: Array[AudioStreamWAV] = []
		for vogal in VOGAIS:
			prontas.append(_silaba(vogal, parametros))
		_guardadas[chave] = prontas
	return _guardadas[chave]


## Soma de harmônicos, mais fortes perto dos formantes da vogal.
static func _silaba(vogal: Vector2, parametros: Dictionary) -> AudioStreamWAV:
	var base := float(parametros.get("tom", 200.0))
	var boca := float(parametros.get("boca", 1.0))  # garganta pequena soa mais aguda
	var nasal := float(parametros.get("nasal", 0.0))
	var trinado := float(parametros.get("trinado", 0.0))
	var pesos: Array[float] = []
	var total := 0.0
	for h in range(1, int(4200.0 / base) + 1):
		var f := h * base
		var peso := 0.25 / h
		peso += 1.0 / (1.0 + pow((f - vogal.x * boca) / 110.0, 2))
		peso += 0.6 / (1.0 + pow((f - vogal.y * boca) / 160.0, 2))
		peso += nasal * 0.9 / (1.0 + pow((f - 2600.0) / 220.0, 2))
		if h % 2 == 0:
			peso *= 1.0 - nasal * 0.7
		pesos.append(peso)
		total += peso
	var amostras := int(DURACAO * TAXA)
	var dados := PackedByteArray()
	dados.resize(amostras * 2)
	var fase := 0.0
	for i in amostras:
		var t := float(i) / TAXA
		fase += TAU * base * (1.0 + trinado * 0.04 * sin(TAU * 14.0 * t)) / TAXA
		var soma := 0.0
		for h in pesos.size():
			soma += pesos[h] * sin(fase * (h + 1))
		var envelope := minf(1.0, t / 0.012) * minf(1.0, (DURACAO - t) / 0.045)
		dados.encode_s16(i * 2, int(clampf(soma / total * envelope * 2.2, -1.0, 1.0) * 32000))
	return _som(dados)


## Um pio curto que sobe: o soluço.
static func _hic(base: float) -> AudioStreamWAV:
	var amostras := int(0.09 * TAXA)
	var dados := PackedByteArray()
	dados.resize(amostras * 2)
	var fase := 0.0
	for i in amostras:
		var x := float(i) / amostras
		fase += TAU * base * (1.0 + 3.0 * x * x) / TAXA
		var envelope := minf(1.0, x * 12.0) * (1.0 - x)
		dados.encode_s16(i * 2, int(sin(fase) * envelope * 30000))
	return _som(dados)


static func _som(dados: PackedByteArray) -> AudioStreamWAV:
	var som := AudioStreamWAV.new()
	som.format = AudioStreamWAV.FORMAT_16_BITS
	som.mix_rate = TAXA
	som.data = dados
	return som
