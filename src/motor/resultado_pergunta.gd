class_name ResultadoPergunta
extends RefCounted

enum Status { RESOLVIDA, PRECISA_IA, RECUSADA }

var status: Status
var eventos: Array[Evento] = []


func _init(p_status: Status, p_eventos: Array[Evento] = []) -> void:
	status = p_status
	eventos = p_eventos
