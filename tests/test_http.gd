extends TesteBase

const Servidor := preload("res://tests/servidor_falso.gd")
const CHAVE := "chave-de-teste-123"
const OK_CORPO := "{\"choices\": [{\"message\": {\"content\": \"oi\"}}]}"
const MENSAGENS: Array[Dictionary] = [{"role": "user", "content": "olá"}]


func _servidor(respostas: Array) -> Servidor:
	var s: Servidor = Servidor.new()
	s.respostas = respostas
	arvore.root.add_child(s)
	return s


func _chamar(s: Servidor, chave := CHAVE, tempo := 5.0) -> ProvedorIA.Retorno:
	var p := ProvedorHTTP.new(s, s.url(), "modelo-x", chave)
	p.tempo_maximo = tempo
	return await p.gerar(MENSAGENS)


func test_pedido_e_resposta() -> void:  # IA-02, IA-03
	var s := _servidor([[200, OK_CORPO]])
	var r := await _chamar(s)
	igual([r.erro, r.texto], [ProvedorIA.Erro.NENHUM, "oi"], "retorno")
	var pedido := s.pedidos[0]
	verificar(pedido.begins_with("POST /v1/chat/completions "), "rota")
	verificar(pedido.contains("Authorization: Bearer " + CHAVE), "cabeçalho")
	for trecho in ["\"model\":\"modelo-x\"", "\"max_tokens\":200", "\"temperature\":0.8"]:
		verificar(pedido.contains(trecho), "corpo sem " + trecho)
	s.queue_free()


func test_sem_chave_nao_manda_cabecalho() -> void:
	var s := _servidor([[200, OK_CORPO]])
	await _chamar(s, "")
	verificar(not s.pedidos[0].contains("Authorization"), "mandou cabeçalho")
	s.queue_free()


func test_parametro_recusado_e_removido_uma_vez() -> void:  # IA-03
	var recusa := "{\"error\": \"temperature is not supported\"}"
	var s := _servidor([[400, recusa], [400, recusa]])
	var r := await _chamar(s)
	igual(r.erro, ProvedorIA.Erro.SERVICO, "erro")
	igual(s.pedidos.size(), 2, "repetições")
	verificar(not s.pedidos[1].contains("temperature"), "não removeu")
	verificar(s.pedidos[1].contains("max_tokens"), "removeu demais")
	s.queue_free()


func test_localhost_vira_ipv4() -> void:
	igual(ProvedorHTTP.endereco("http://localhost:11434/v1/"),
		"http://127.0.0.1:11434/v1/chat/completions", "localhost")
	igual(ProvedorHTTP.endereco("https://localhost.exemplo.com/v1"),
		"https://localhost.exemplo.com/v1/chat/completions", "outro nome")


func test_erros() -> void:  # IA-05, IA-12
	for caso: Array in [[401, ProvedorIA.Erro.CHAVE], [403, ProvedorIA.Erro.CHAVE],
			[500, ProvedorIA.Erro.SERVICO], [302, ProvedorIA.Erro.REDE]]:
		var s := _servidor([[caso[0], "{\"error\": \"%s\"}" % CHAVE]])
		var r := await _chamar(s)
		# 302 sem Location pode ser tratado como erro do serviço.
		if caso[0] == 302:
			verificar(r.erro != ProvedorIA.Erro.NENHUM, "302 aceito")
		else:
			igual(r.erro, caso[1], "código %d" % caso[0])
		verificar(not r.texto.contains(CHAVE), "chave no retorno")
		s.queue_free()


func test_tempo_esgotado() -> void:  # IA-03
	var s := _servidor([])
	var r := await _chamar(s, CHAVE, 0.3)
	igual(r.erro, ProvedorIA.Erro.TEMPO, "erro")
	s.queue_free()


func test_codigo_do_jogo_nao_escreve_em_log() -> void:  # IA-05
	var escrita := RegEx.create_from_string("\\b(print\\w*|push_error|push_warning)\\(")
	for pasta: String in ["res://src", "res://src/ia", "res://src/motor", "res://scenes"]:
		for arquivo in DirAccess.get_files_at(pasta):
			if arquivo.ends_with(".gd"):
				var fonte := FileAccess.get_file_as_string(pasta.path_join(arquivo))
				verificar(escrita.search(fonte) == null, "escreve em log: " + arquivo)


func test_aquece_o_modelo_local_e_a_pergunta_espera() -> void:  # IA-17
	var s := _servidor([])  # a carga fica sem resposta até estourar o tempo
	var p := ProvedorHTTP.new(s, s.url(), "modelo-x", "")
	p.tempo_aquecimento = 0.5
	p.tempo_maximo = 0.3
	p.aquecer()
	verificar(p.aquecendo, "não começou a aquecer")
	p.aquecer()  # não repete enquanto carrega
	await arvore.create_timer(0.25).timeout
	igual(s.pedidos.size(), 1, "pedidos durante a carga")
	verificar(s.pedidos[0].contains("\"max_tokens\":1"), "carga pede mais que 1 token")
	s.respostas = [[200, OK_CORPO]]
	var r := await p.gerar(MENSAGENS)
	igual([r.erro, r.texto], [ProvedorIA.Erro.NENHUM, "oi"], "resposta depois da carga")
	verificar(not p.aquecendo, "continuou aquecendo")
	igual(s.pedidos.size(), 2, "pedidos")
	s.queue_free()


func test_etiqueta_mostra_a_carga_e_o_resultado() -> void:  # IA-17
	var s := _servidor([])
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_etiqueta.cfg")
	partida.config.base_url = s.url()
	partida.config.modelo = "m"
	partida.config.sem_ia = false
	arvore.root.add_child(partida)
	var aviso := AvisoModelo.new(partida)
	arvore.root.add_child(aviso)
	aviso._process(0.1)
	verificar(not aviso.visible, "à mostra sem carga")
	partida.servico.provedor.tempo_aquecimento = 0.3
	partida.aquecer()
	aviso._process(1.5)
	verificar(aviso.visible and aviso.texto.text.begins_with("Carregando"), "não avisou")
	await arvore.create_timer(0.6).timeout
	verificar(aviso.visible and aviso.texto.text.begins_with("Não deu"), "sem o resultado")
	aviso._process(AvisoModelo.TEMPO_DO_RESULTADO + 1.0)
	verificar(not aviso.visible, "não sumiu")
	aviso.free()
	partida.free()
	s.queue_free()


func test_servico_remoto_nao_e_aquecido() -> void:  # IA-17
	var no := Node.new()
	arvore.root.add_child(no)
	var p := ProvedorHTTP.new(no, "https://api.exemplo.com/v1", "m", CHAVE)
	p.aquecer()
	verificar(not p.aquecendo and no.get_child_count() == 0, "mandou pedido")
	for url in ["http://localhost:11434/v1", "http://127.0.0.1/v1"]:
		verificar(Config.url_local(url), "não é local: " + url)
	for url in ["https://localhost.exemplo.com/v1", "https://127.0.0.1.exemplo.com",
			"http://localhost@exemplo.com/v1"]:
		verificar(not Config.url_local(url), "virou local: " + url)
	no.queue_free()


func test_carga_comeca_no_titulo_e_vale_na_partida() -> void:  # IA-17
	var s := _servidor([])
	var partida: Node = load("res://src/partida.gd").new()
	partida.config = Config.new("user://teste_carga.cfg")
	partida.config.base_url = s.url()
	partida.config.modelo = "m"
	partida.config.sem_ia = false
	arvore.root.add_child(partida)
	var principal: Control = load("res://scenes/principal.tscn").instantiate()
	principal.partida = partida
	arvore.root.add_child(principal)
	var do_titulo: ProvedorIA = partida.servico.provedor
	verificar(do_titulo.aquecendo, "o título não começou a carga")
	principal.ir("jogar")
	verificar(partida.servico.provedor == do_titulo, "a partida perdeu a carga")
	await arvore.create_timer(0.25).timeout
	igual(s.pedidos.size(), 1, "pedidos de carga")
	partida.config.modelo = "outro"
	principal.ir("titulo")
	verificar(partida.servico.provedor != do_titulo, "modelo trocado não carregou")
	principal.free()
	partida.free()
	s.queue_free()


func test_so_https_fora_da_maquina() -> void:  # IA-06
	for url in ["https://api.exemplo.com/v1", "http://localhost:11434/v1", "http://127.0.0.1/v1"]:
		verificar(Config.url_permitida(url), "recusou " + url)
	for url in ["http://api.exemplo.com/v1", "http://localhost.exemplo.com/v1", "ftp://x",
			"http://localhost@exemplo.com/v1", "http://127.0.0.1.exemplo.com", "exemplo.com", ""]:
		verificar(not Config.url_permitida(url), "aceitou " + url)


func test_chave_vem_do_ambiente_antes_do_arquivo() -> void:  # IA-04
	var anterior := OS.get_environment(Config.VARIAVEL)
	OS.unset_environment(Config.VARIAVEL)
	var c := Config.new("user://teste_config.cfg")
	c.base_url = "https://api.exemplo.com/v1"
	c.modelo = "m"
	c.chave_salva = "do-arquivo"
	c.sem_ia = false
	c.salvar()
	var lida := Config.new("user://teste_config.cfg")
	lida.carregar()
	igual(lida.chave(), "do-arquivo", "arquivo")
	verificar(lida.criar_provedor(arvore.root) is ProvedorHTTP, "provedor HTTP")
	lida.sem_ia = true
	verificar(lida.criar_provedor(arvore.root) is ProvedorFalso, "modo sem IA")
	OS.set_environment(Config.VARIAVEL, "do-ambiente")
	igual(lida.chave(), "do-ambiente", "ambiente")
	OS.set_environment(Config.VARIAVEL, anterior)
	DirAccess.remove_absolute("user://teste_config.cfg")


func test_tela_mascara_a_chave_e_avisa() -> void:  # IA-05, IA-07, IA-16
	var tela: Control = load("res://scenes/configuracao.tscn").instantiate()
	tela.config = Config.new("user://teste_tela.cfg")
	arvore.root.add_child(tela)
	verificar(tela.campo_chave.secret, "chave visível")
	verificar(tela.AVISO.contains("enviadas ao serviço"), "sem aviso de envio")
	verificar(tela.AVISO.contains("texto puro"), "sem aviso do arquivo")
	igual(tela.botao_testar.text, "Testar conexão", "botão")
	igual(tela.caixa_sem_ia.text, "Jogar sem IA", "opção")
	tela.free()
