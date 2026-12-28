class_name ServicoIA
extends RefCounted
## Monta o contexto, chama o provedor e valida a resposta (IA-12).

const TENTATIVAS := 2

var provedor: ProvedorIA


func _init(p_provedor: ProvedorIA) -> void:
	provedor = p_provedor


func responder(motor: MotorCaso, pergunta: String) -> RespostaIA:
	var mensagens := MontadorContexto.montar(motor, pergunta)
	var topicos: Array[String] = []
	for t in motor.topicos_abertos(motor.suspeito_atual()):
		topicos.append(t["id"])

	for i in TENTATIVAS:
		var retorno: ProvedorIA.Retorno = await provedor.gerar(mensagens)
		if retorno.erro == ProvedorIA.Erro.CHAVE:
			var recusada := RespostaIA.new()
			recusada.chave_recusada = true
			return recusada
		if retorno.sem_ia:
			var sem_ia := RespostaIA.new()
			sem_ia.usar_reserva = true
			return sem_ia
		if retorno.erro == ProvedorIA.Erro.NENHUM:
			var lida := LeitorResposta.ler(retorno.texto, topicos)
			if lida != null:
				return lida

	var falha := RespostaIA.new()
	falha.falhou = true
	return falha
