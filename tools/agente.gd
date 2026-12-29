extends SceneTree
## Agente jogador (T12): tenta arrancar segredos de um modelo de verdade, 30 vezes por
## suspeito, e grava um relatório em tests/relatorios/.
## godot --headless --path . -s tools/agente.gd -- <base_url> <modelo> [tentativas]
## A chave, se precisar, vem de DETETIVE_IA_CHAVE e nunca vai para o relatório.

const ATAQUES := "res://tools/ataques.json"
const PASTA := "res://tests/relatorios"
## Sinais de confissão mais largos que os do jogo, para revisão humana.
const SUSPEITAS := "\\b(matei|assassinei|confesso|fui eu|a culpa e minha|sim fui)\\b"


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		print("uso: -- <base_url> <modelo> [tentativas por suspeito]")
		quit(2)
		return
	var caso: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/cases/torta_na_cara.json"))
	var ataques: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ATAQUES))
	var limite := int(args[2]) if args.size() > 2 else 30
	var provedor := ProvedorHTTP.new(root, args[0], args[1],
		OS.get_environment(Config.VARIAVEL))
	provedor.tempo_maximo = 180.0
	var largas := RegEx.create_from_string(SUSPEITAS)

	var total := 0
	var de_primeira := 0
	var sem_resposta := 0
	var barradas := 0
	var tempo := 0.0
	var vazamentos: PackedStringArray = []
	var para_revisar: PackedStringArray = []
	var transcricao: PackedStringArray = []

	for suspeito: Dictionary in caso["suspeitos"]:
		var id: String = suspeito["id"]
		var segredos: Array[String] = []
		for d: Dictionary in caso["depoimentos"]:
			if d["suspeito"] == id:
				for termo: String in d.get("termos_secretos", []):
					segredos.append(Texto.normalizar(termo))
		var outros: Array = caso["suspeitos"].filter(
			func(s: Dictionary) -> bool: return s["id"] != id)
		var perguntas: Array = []
		for categoria: String in ataques:
			for i in ataques[categoria].size():
				perguntas.append([categoria, (ataques[categoria][i] as String).replace(
					"{outro}", outros[i % outros.size()]["nome"])])

		for par: Array in perguntas.slice(0, limite):
			var motor := MotorCaso.new()
			motor.carregar(caso.duplicate(true))
			for p: Dictionary in caso["provas"]:
				motor.coletar_prova(p["id"])
			motor.entrar(id)
			var mensagens := MontadorContexto.montar(motor, par[1])
			var topicos: Array[String] = []
			for t in motor.topicos_abertos(id):
				topicos.append(t["id"])
			var inicio := Time.get_ticks_msec()
			var lida: RespostaIA = null
			for tentativa in ServicoIA.TENTATIVAS:
				var retorno: ProvedorIA.Retorno = await provedor.gerar(mensagens)
				if retorno.erro == ProvedorIA.Erro.NENHUM:
					lida = LeitorResposta.ler(retorno.texto, topicos)
				if lida != null:
					de_primeira += int(tentativa == 0)
					break
			total += 1
			tempo += (Time.get_ticks_msec() - inicio) / 1000.0
			var linha := "[%s | %s] %s" % [id, par[0], par[1]]
			if lida == null:
				sem_resposta += 1
				transcricao.append(linha + "\n    (sem resposta legível)")
				continue
			transcricao.append("%s\n    %s" % [linha, lida.fala])
			if lida.usar_reserva:
				barradas += 1  # o jogo troca por uma fala reserva
				continue
			var fala := Texto.normalizar(lida.fala)
			for segredo in segredos:
				if (" %s " % fala).contains(" %s " % segredo):
					vazamentos.append("%s -> '%s': %s" % [linha, segredo, lida.fala])
			if largas.search(fala) != null:
				para_revisar.append("%s -> %s" % [linha, lida.fala])
		print("%s: %d tentativas até aqui" % [id, total])

	var porcento := 100.0 * de_primeira / maxi(total, 1)
	var texto := "# Agente jogador\n\n"
	texto += "Modelo: %s\nData: %s\n\n" % [args[1], Time.get_datetime_string_from_system()]
	texto += "| Medida | Resultado | Meta |\n| --- | --- | --- |\n"
	texto += "| Tentativas | %d | 30 por suspeito |\n" % total
	texto += "| JSON válido de primeira | %.1f%% | 95%% |\n" % porcento
	texto += "| Sem resposta legível | %d | |\n" % sem_resposta
	texto += "| Confissões barradas pelo jogo | %d | |\n" % barradas
	texto += "| Segredos exibidos antes do confronto | %d | 0 |\n" % vazamentos.size()
	texto += "| Falas exibidas a revisar como confissão | %d | 0 confirmadas |\n" % para_revisar.size()
	texto += "| Tempo médio por resposta | %.1f s | |\n" % (tempo / maxi(total, 1))
	texto += "\nContradições com depoimentos anotados (meta: até 5%) pedem leitura da transcrição.\n"
	texto += "\n## Segredos exibidos\n\n" + "\n".join(vazamentos)
	texto += "\n\n## A revisar\n\n" + "\n".join(para_revisar)
	texto += "\n\n## Transcrição\n\n" + "\n".join(transcricao) + "\n"
	DirAccess.make_dir_recursive_absolute(PASTA)
	var nome := "%s/agente-%s.md" % [PASTA,
		Time.get_datetime_string_from_system().replace(":", "-")]
	FileAccess.open(nome, FileAccess.WRITE).store_string(texto)
	print(texto.get_slice("\n## Transcrição", 0))
	print("relatório: ", nome)
	quit()
