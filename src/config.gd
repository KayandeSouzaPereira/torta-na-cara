class_name Config
extends RefCounted
## Configuração da IA, do vídeo e do áudio. O arquivo é texto puro (IA-04). Nunca registre a chave (IA-05).

const VARIAVEL := "DETETIVE_IA_CHAVE"

var caminho: String
var base_url: String = ""
var modelo: String = ""
var chave_salva: String = ""
var sem_ia: bool = true
var reduzir_tremor: bool = false  # ART-05
# UI-10
var tela_cheia: bool = false
var vsync: bool = true
var volume: float = 0.8  # de 0 a 1
var voz_ligada: bool = true
## As dicas da primeira vez já foram lidas (UI-06).
var dicas_vistas: bool = false


func _init(p_caminho: String = "user://config.cfg") -> void:
	caminho = p_caminho


func carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(caminho) != OK:
		return
	base_url = cfg.get_value("ia", "base_url", "")
	modelo = cfg.get_value("ia", "modelo", "")
	chave_salva = cfg.get_value("ia", "chave", "")
	sem_ia = cfg.get_value("ia", "sem_ia", true)
	reduzir_tremor = cfg.get_value("video", "reduzir_tremor", false)
	tela_cheia = cfg.get_value("video", "tela_cheia", false)
	vsync = cfg.get_value("video", "vsync", true)
	volume = clampf(cfg.get_value("audio", "volume", 0.8), 0.0, 1.0)
	voz_ligada = cfg.get_value("audio", "voz", true)
	dicas_vistas = cfg.get_value("jogo", "dicas_vistas", false)


func salvar() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("ia", "base_url", base_url)
	cfg.set_value("ia", "modelo", modelo)
	cfg.set_value("ia", "chave", chave_salva)
	cfg.set_value("ia", "sem_ia", sem_ia)
	cfg.set_value("video", "reduzir_tremor", reduzir_tremor)
	cfg.set_value("video", "tela_cheia", tela_cheia)
	cfg.set_value("video", "vsync", vsync)
	cfg.set_value("audio", "volume", volume)
	cfg.set_value("audio", "voz", voz_ligada)
	cfg.set_value("jogo", "dicas_vistas", dicas_vistas)
	return cfg.save(caminho)


## Põe em prática o vídeo e o áudio.
func aplicar() -> void:
	Ps1.reduzir_tremor(reduzir_tremor)
	aplicar_volume(volume)
	Voz.ligada = voz_ligada
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if tela_cheia != cheia:  # não desfaz uma janela maximizada
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia
			else DisplayServer.WINDOW_MODE_WINDOWED)


static func aplicar_volume(valor: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(valor))
	AudioServer.set_bus_mute(0, valor <= 0.0)


## A variável de ambiente vale mais que o arquivo (IA-04).
func chave() -> String:
	var ambiente := OS.get_environment(VARIAVEL).strip_edges()
	return ambiente if not ambiente.is_empty() else chave_salva.strip_edges()


## HTTPS, exceto na própria máquina (IA-06).
static func url_permitida(url: String) -> bool:
	var partes := RegEx.create_from_string(
		"^(https?)://([A-Za-z0-9.\\-]+)(:[0-9]{1,5})?(/[^\\s?#]*)?$").search(url)
	if partes == null:
		return false
	return partes.get_string(1) == "https" or url_local(url)


static func url_local(url: String) -> bool:
	return RegEx.create_from_string(
		"^https?://(?i:localhost|127\\.0\\.0\\.1)(:[0-9]{1,5})?(/[^\\s?#]*)?$").search(url) != null


## Provedor de acordo com a configuração. `no` hospeda as requisições.
func criar_provedor(no: Node) -> ProvedorIA:
	if sem_ia or modelo.is_empty() or not url_permitida(base_url):
		return ProvedorFalso.new()
	return ProvedorHTTP.new(no, base_url, modelo, chave())
