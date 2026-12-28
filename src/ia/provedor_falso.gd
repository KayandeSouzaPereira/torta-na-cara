class_name ProvedorFalso
extends ProvedorIA
## Modo sem IA. Nos testes, `fila` roteiriza as respostas.

var fila: Array[ProvedorIA.Retorno] = []
var chamadas: Array = []


func gerar(mensagens: Array[Dictionary]) -> ProvedorIA.Retorno:
	chamadas.append(mensagens)
	if not fila.is_empty():
		return fila.pop_front()
	var r := ProvedorIA.Retorno.new()
	r.sem_ia = true
	return r
