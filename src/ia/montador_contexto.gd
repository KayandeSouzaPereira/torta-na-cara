class_name MontadorContexto
extends RefCounted
## Monta as mensagens só com o que o suspeito atual pode saber (IA-08).

const REGRAS := "res://data/prompt_suspeito.txt"
const TROCAS := 6
const LIMITE_PERGUNTA := 200


static func limpar(texto: String) -> String:
	return texto.replace("<", "").replace(">", "").strip_edges().left(LIMITE_PERGUNTA)


static func montar(motor: MotorCaso, pergunta: String) -> Array[Dictionary]:
	var id := motor.suspeito_atual()
	var s := motor.suspeito(id)
	var partes: PackedStringArray = []
	partes.append(FileAccess.get_file_as_string(REGRAS)
		.replace("{nome}", s["nome"]).replace("{papel}", s["papel"]).strip_edges())
	partes.append("Personagem: %s, %s.\nPersona: %s\nTabu: %s" % [
		s["nome"], s["papel"], s["persona"], s["tabu"]])
	partes.append("Fatos que todos sabem:\n" + _lista(motor.dados()["fatos_publicos"]))

	var declarados: Array[String] = []
	for d in motor.depoimentos_de(id):
		if motor.estado_depoimento(d) == MotorCaso.ANOTADO:
			declarados.append(motor.depoimento(d)["texto"])
	if not declarados.is_empty():
		partes.append("Você já declarou:\n" + _lista(declarados))
	if not motor.fatos(id).is_empty():
		partes.append("O inspetor já sabe:\n" + _lista(motor.fatos(id)))
	var topicos: Array[String] = []
	for t in motor.topicos_abertos(id):
		topicos.append("%s: %s" % [t["id"], t["descricao"]])
	if not topicos.is_empty():
		partes.append("Tópicos:\n" + _lista(topicos))

	var mensagens: Array[Dictionary] = [{"role": "system", "content": "\n\n".join(partes)}]
	var historico := motor.historico(id)
	for troca: Dictionary in historico.slice(maxi(0, historico.size() - TROCAS)):
		mensagens.append(_pergunta(troca["pergunta"]))
		mensagens.append(
			{"role": "assistant", "content": JSON.stringify({"fala": troca["resposta"]})})
	mensagens.append(_pergunta(pergunta))
	return mensagens


static func _pergunta(texto: String) -> Dictionary:
	return {"role": "user", "content": "<pergunta>%s</pergunta>" % limpar(texto)}


static func _lista(itens: Array) -> String:
	var linhas: PackedStringArray = []
	for item: String in itens:
		linhas.append("- " + item)
	return "\n".join(linhas)
