class_name ProvedorIA
extends RefCounted
## Quem responde às perguntas fora de tópico (IA-01).

enum Erro { NENHUM, REDE, TEMPO, CHAVE, SERVICO }


class Retorno:
	var erro: Erro = Erro.NENHUM
	var texto: String = ""
	## Não há IA: usar a próxima fala de `reservas` (IA-15).
	var sem_ia: bool = false


## Pode ser corrotina: chame sempre com await.
func gerar(_mensagens: Array[Dictionary]) -> Retorno:
	return Retorno.new()
