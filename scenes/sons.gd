class_name Sons
extends Node
## Efeitos sonoros dos eventos do jogo, sintetizados aqui, sem arquivo de áudio (T11).
## Quem quiser som chama `Sons.tocar(nome)`. Sem um nó na árvore, nada acontece.

const TAXA := 22050
const NOMES: Array[String] = [
	"carimbo", "torta", "garfos", "mesa", "queda", "papel", "erro", "vitoria", "derrota"]
## Gestos que fazem barulho.
const DO_GESTO := {"bater_mesa": "mesa", "desmaiar": "queda", "derrubar_garfos": "garfos"}
const VOZES := 4

## O último pedido, para os testes.
static var ultimo: String = ""
static var _no: Sons
static var _prontos: Dictionary = {}

var _tocadores: Array[AudioStreamPlayer] = []
var _vez: int = 0


func _ready() -> void:
	for i in VOZES:
		var t := AudioStreamPlayer.new()
		t.volume_db = -6.0
		add_child(t)
		_tocadores.append(t)
	_no = self


func _exit_tree() -> void:
	for t in _tocadores:
		t.stop()
	if _no == self:
		_no = null


static func tocar(nome: String) -> void:
	if not nome in NOMES:
		return
	ultimo = nome
	if _no == null:
		return
	var t := _no._tocadores[_no._vez]
	_no._vez = (_no._vez + 1) % VOZES
	t.stream = som(nome)
	t.play()


static func som(nome: String) -> AudioStreamWAV:
	if not _prontos.has(nome):
		_prontos[nome] = _sintetizar(nome)
	return _prontos[nome]


static func _sintetizar(nome: String) -> AudioStreamWAV:
	var sorte := RandomNumberGenerator.new()
	sorte.seed = hash(nome)  # o mesmo som em toda partida
	var duracao: float = {"carimbo": 0.18, "torta": 0.45, "garfos": 0.7, "mesa": 0.22,
		"queda": 0.5, "papel": 0.22, "erro": 0.35, "vitoria": 0.9, "derrota": 1.0}[nome]
	var amostras := int(duracao * TAXA)
	var dados := PackedByteArray()
	dados.resize(amostras * 2)
	var abafado := 0.0
	for i in amostras:
		var t := float(i) / TAXA
		var x := float(i) / amostras
		var ruido := sorte.randf_range(-1.0, 1.0)
		var v := 0.0
		match nome:
			"carimbo":  # pancada seca
				abafado = lerpf(abafado, ruido, 0.25)
				v = sin(TAU * 95.0 * t) * exp(-t * 28.0) + abafado * exp(-t * 60.0)
			"torta":  # estalo molhado que escorre
				abafado = lerpf(abafado, ruido, lerpf(0.5, 0.04, x))
				v = abafado * exp(-t * 7.0) * 1.8 + sin(TAU * lerpf(180.0, 60.0, x) * t) * exp(-t * 14.0) * 0.6
			"garfos":  # três talheres no chão, um depois do outro
				for queda: Vector2 in [Vector2(0.0, 2100), Vector2(0.13, 2750), Vector2(0.31, 1850)]:
					var d := t - queda.x
					if d >= 0.0:
						v += (sin(TAU * queda.y * d) + 0.6 * sin(TAU * queda.y * 2.76 * d)) \
							* exp(-d * 11.0) * 0.3
			"mesa":
				v = (sin(TAU * 130.0 * t) + 0.5 * sin(TAU * 210.0 * t)) * exp(-t * 22.0) * 0.8 \
					+ ruido * exp(-t * 90.0) * 0.4
			"queda":
				abafado = lerpf(abafado, ruido, 0.08)
				v = sin(TAU * lerpf(110.0, 40.0, x) * t) * exp(-t * 7.0) + abafado * exp(-t * 9.0)
			"papel":
				abafado = lerpf(abafado, ruido, 0.7)
				v = (ruido - abafado) * sin(PI * x) * (0.6 + 0.4 * sin(TAU * 23.0 * t))
			"erro":  # duas notas que descem
				var f := 220.0 if x < 0.45 else 160.0
				v = signf(sin(TAU * f * t)) * 0.3 * (1.0 - x)
			"vitoria":
				var notas: Array[float] = [523.25, 659.25, 783.99, 1046.5]
				var n := mini(int(x * 5.0), 3)
				v = (sin(TAU * notas[n] * t) + 0.3 * sin(TAU * notas[n] * 2.0 * t)) * 0.45 * (1.0 - x * x)
			"derrota":  # trombone triste
				var notas: Array[float] = [293.66, 277.18, 261.63, 246.94]
				var n := mini(int(x * 4.0), 3)
				var f := notas[n] * (1.0 + (0.02 * sin(TAU * 6.0 * t) if n == 3 else 0.0))
				v = (sin(TAU * f * t) + 0.5 * sin(TAU * f * 2.0 * t) + 0.25 * sin(TAU * f * 3.0 * t)) \
					* 0.3 * (1.0 - x * 0.6)
		# Rampas curtas nas pontas, para não estalar.
		v *= minf(1.0, t / 0.002) * minf(1.0, (duracao - t) / 0.02)
		dados.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = TAXA
	s.data = dados
	return s
