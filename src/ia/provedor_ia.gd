class_name ProvedorIA
extends RefCounted
## Quem responde às perguntas fora de tópico (IA-01).

enum Erro { NENHUM, REDE, TEMPO, CHAVE, SERVICO }


class Retorno:
	var erro: Erro = Erro.NENHUM
	var texto: String = ""
	## Não há IA: usar a próxima fala de `reservas` (IA-15).
	var sem_ia: bool = false


## Verdadeiro enquanto o modelo local é carregado (IA-17).
var aquecendo: bool = false
## A última carga terminou bem.
var carregou: bool = false


## Adianta a carga do modelo, quando há o que carregar (IA-17).
func aquecer() -> void:
	pass


## Mesmo serviço, modelo e chave.
func igual_a(_outro: ProvedorIA) -> bool:
	return false


## Pode ser corrotina: chame sempre com await.
func gerar(_mensagens: Array[Dictionary]) -> Retorno:
	return Retorno.new()
