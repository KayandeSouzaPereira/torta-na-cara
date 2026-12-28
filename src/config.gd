class_name Config
extends RefCounted
## Configuração da IA. O arquivo é texto puro (IA-04). Nunca registre a chave (IA-05).

const VARIAVEL := "DETETIVE_IA_CHAVE"

var caminho: String
var base_url: String = ""
var modelo: String = ""
var chave_salva: String = ""
var sem_ia: bool = true
var reduzir_tremor: bool = false  # ART-05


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


func salvar() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("ia", "base_url", base_url)
	cfg.set_value("ia", "modelo", modelo)
	cfg.set_value("ia", "chave", chave_salva)
	cfg.set_value("ia", "sem_ia", sem_ia)
	cfg.set_value("video", "reduzir_tremor", reduzir_tremor)
	return cfg.save(caminho)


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
