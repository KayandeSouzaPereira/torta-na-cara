class_name RespostaIA
extends RefCounted
## Resposta já validada, pronta para o motor.

var fala: String = ""
var emocao: String = "neutro"
var gesto: String = "nenhum"
## Vazio quando não há tópico.
var topico: String = ""
## Trocar a fala pela próxima de `reservas` (modo sem IA e IA-13).
var usar_reserva: bool = false
## A chamada falhou: o fôlego gasto é devolvido (IA-12).
var falhou: bool = false
## Erro 401 ou 403: mostra o aviso no lugar de uma fala.
var chave_recusada: bool = false
