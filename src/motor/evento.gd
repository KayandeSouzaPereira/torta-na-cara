class_name Evento
extends RefCounted
## Descreve o que a interface deve mostrar.

enum Tipo { FALA, ANOTADO, REFUTADO, PROVA_LIBERADA, CREDIBILIDADE, FOLEGO, FASE }

var tipo: Tipo
var suspeito: String = ""
## Depoimento, prova ou fase, conforme o tipo.
var id: String = ""
var texto: String = ""
## Fôlego ou credibilidade restante.
var valor: int = 0
var emocao: String = "neutro"
var gesto: String = "nenhum"


func _init(p_tipo: Tipo, p_suspeito: String = "", p_id: String = "",
		p_texto: String = "", p_valor: int = 0) -> void:
	tipo = p_tipo
	suspeito = p_suspeito
	id = p_id
	texto = p_texto
	valor = p_valor
