extends RefCounted
## Atalhos usados pelos testes.

const INICIAIS: Array[String] = [
	"torta_gelada", "laudo_galo", "bigode_batom", "garfo_prata", "ketchup_monogramado"]


static func caso() -> Dictionary:
	return JSON.parse_string(
		FileAccess.get_file_as_string("res://data/cases/torta_na_cara.json"))


static func motor_novo() -> MotorCaso:
	var m := MotorCaso.new()
	m.carregar(caso())
	return m


static func motor_pronto() -> MotorCaso:
	var m := motor_novo()
	for id in INICIAIS:
		m.coletar_prova(id)
	return m


static func motor_em(suspeito: String) -> MotorCaso:
	var m := motor_pronto()
	m.entrar(suspeito)
	return m


static func resposta(fala: String, topico: String) -> RespostaIA:
	var r := RespostaIA.new()
	r.fala = fala
	r.topico = topico
	return r


static func tem(eventos: Array[Evento], tipo: Evento.Tipo, id: String = "") -> bool:
	return eventos.any(
		func(e: Evento) -> bool: return e.tipo == tipo and (id.is_empty() or e.id == id))


static func tem_texto(eventos: Array[Evento], texto: String) -> bool:
	return eventos.any(func(e: Evento) -> bool: return e.texto == texto)
