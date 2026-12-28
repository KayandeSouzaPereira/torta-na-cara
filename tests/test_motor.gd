extends TesteBase

const Caso := preload("res://tests/apoio.gd")


func _sem_custo(m: MotorCaso, suspeito: String) -> Array:
	return [m.folego(suspeito), m.credibilidade]


func test_abertura_anotada_sem_folego() -> void:  # INT-01
	var m := Caso.motor_pronto()
	var ev := m.entrar("chantilly")
	verificar(Caso.tem(ev, Evento.Tipo.ANOTADO, "D1"), "abertura não anotada")
	verificar(Caso.tem(ev, Evento.Tipo.FALA, "D1"), "abertura não exibida")
	igual(m.folego("chantilly"), 8, "fôlego")
	igual(m.entrar("chantilly").size(), 0, "segunda entrada repete a abertura")


func test_so_abre_com_todas_as_provas() -> void:  # INT-02
	var m := Caso.motor_novo()
	for id in ["torta_gelada", "laudo_galo", "bigode_batom", "garfo_prata"]:
		verificar(m.coletar_prova(id), "não coletou " + id)
	igual(m.entrar("chantilly").size(), 0, "entrou sem as 5 provas")
	igual(m.acusar("banha", {}), "", "acusou sem as 5 provas")
	verificar(not m.coletar_prova("luva_chantilly"), "coletou prova não inicial")
	verificar(not m.coletar_prova("garfo_prata"), "coletou duas vezes")
	m.coletar_prova("ketchup_monogramado")
	verificar(m.entrar("chantilly").size() > 0, "não entrou com as 5 provas")


func test_pergunta_custa_um_folego_e_vazia_nao_custa() -> void:  # INT-03
	var m := Caso.motor_em("chantilly")
	var r := m.perguntar("   ")
	igual(r.status, ResultadoPergunta.Status.RECUSADA, "vazia")
	igual(r.eventos.size(), 0, "eventos da vazia")
	igual(m.folego("chantilly"), 8, "fôlego após vazia")
	m.perguntar("como foi o almoço?")
	igual(m.folego("chantilly"), 7, "fôlego")


func test_palavra_chave_resolve_sem_ia() -> void:  # INT-04
	for texto in ["E o ALMOÇO?", "o almoco foi bom?", "Suflê!", "gostou do sufle?"]:
		var m := Caso.motor_em("chantilly")
		var r := m.perguntar(texto)
		igual(r.status, ResultadoPergunta.Status.RESOLVIDA, texto)
		verificar(Caso.tem(r.eventos, Evento.Tipo.ANOTADO, "D2"), "D2 não anotado: " + texto)


func test_palavra_chave_so_por_palavra_inteira() -> void:  # INT-04
	var m := Caso.motor_em("soluco")
	igual(m.perguntar("que blusa bonita").status, ResultadoPergunta.Status.PRECISA_IA, "blusa")


func test_primeiro_topico_do_json() -> void:  # INT-04
	var m := Caso.motor_em("banha")
	var r := m.perguntar("a torta do almoço")
	verificar(Caso.tem(r.eventos, Evento.Tipo.ANOTADO, "D8"), "almoço vem antes de torta no JSON")


func test_topico_ja_anotado_vai_para_a_ia() -> void:  # INT-04, INT-05
	var m := Caso.motor_em("chantilly")
	m.perguntar("almoço")
	igual(m.perguntar("almoço").status, ResultadoPergunta.Status.PRECISA_IA, "repetida")


func test_topico_da_ia_descarta_a_fala() -> void:  # INT-05
	var m := Caso.motor_em("chantilly")
	m.perguntar("o que houve ao meio-dia?")
	var ev := m.aplicar_resposta_ia(Caso.resposta("inventei tudo", "almoco"))
	verificar(Caso.tem(ev, Evento.Tipo.ANOTADO, "D2"), "D2 não anotado")
	verificar(not Caso.tem_texto(ev, "inventei tudo"), "fala da IA exibida")


func test_fala_da_ia_nao_anota() -> void:  # INT-06
	var m := Caso.motor_em("chantilly")
	m.perguntar("que horas são?")
	var ev := m.aplicar_resposta_ia(Caso.resposta("Hora de desmaiar.", ""))
	verificar(Caso.tem_texto(ev, "Hora de desmaiar."), "fala não exibida")
	verificar(not Caso.tem(ev, Evento.Tipo.ANOTADO), "anotou fala livre")


func test_pendente_bloqueia_tudo() -> void:  # INT-07
	var m := Caso.motor_em("chantilly")
	m.entrar("soluco")
	m.entrar("chantilly")
	m.perguntar("que horas são?")
	verificar(m.pendente(), "não ficou pendente")
	igual(m.perguntar("oi").status, ResultadoPergunta.Status.RECUSADA, "pergunta")
	igual(m.confrontar("D1", "bigode_batom").size(), 0, "confronto")
	igual(m.entrar("soluco").size(), 0, "troca")
	igual(m.suspeito_atual(), "chantilly", "suspeito trocado")
	igual(m.acusar("banha", {}), "", "acusação")
	igual(m.folego("chantilly"), 7, "fôlego")


func test_folego_zero_desabafa_e_recusa() -> void:  # INT-08, INT-09
	var m := Caso.motor_em("banha")
	var ultimos: Array[Evento] = []
	for i in 8:
		m.perguntar("que horas são?")
		ultimos = m.aplicar_resposta_ia(Caso.resposta("Sei lá.", ""))
	igual(m.folego("banha"), 0, "fôlego")
	verificar(Caso.tem(ultimos, Evento.Tipo.ANOTADO, "D6"), "D6 no desabafo")
	verificar(Caso.tem(ultimos, Evento.Tipo.ANOTADO, "D8"), "D8 no desabafo")
	var r := m.perguntar("e a torta?")
	igual(r.status, ResultadoPergunta.Status.RECUSADA, "status")
	verificar(Caso.tem_texto(r.eventos, m.suspeito("banha")["recusa"]), "sem texto de recusa")
	verificar(Caso.tem(m.confrontar("D6", "torta_gelada"), Evento.Tipo.REFUTADO, "D6"), "confronto")
	igual(m.folego("banha"), 3, "fôlego após acerto")


func test_confronto_exige_anotado_do_atual_e_prova_possuida() -> void:  # INT-10
	var m := Caso.motor_em("chantilly")
	igual(m.confrontar("D3", "garfo_prata").size(), 0, "depoimento de outro")
	igual(m.confrontar("D2", "bigode_batom").size(), 0, "não anotado")
	igual(m.confrontar("D1", "luva_chantilly").size(), 0, "prova que não tem")
	igual(m.credibilidade, 5, "credibilidade")


func test_acerto_libera_e_recupera_folego() -> void:  # INT-11
	var m := Caso.motor_em("chantilly")
	for i in 2:
		m.perguntar("que horas são?")
		m.aplicar_resposta_ia(Caso.resposta("Hm.", ""))
	var ev := m.confrontar("D1", "bigode_batom")
	verificar(Caso.tem(ev, Evento.Tipo.REFUTADO, "D1"), "D1 não refutado")
	verificar(Caso.tem(ev, Evento.Tipo.PROVA_LIBERADA, "etiqueta_freezer"), "sem etiqueta")
	igual(m.estado_depoimento("D1"), MotorCaso.REFUTADO, "estado")
	verificar(m.tem_prova("etiqueta_freezer"), "não possui a etiqueta")
	igual(m.fatos("chantilly").size(), 1, "fato")
	igual(m.folego("chantilly"), 8, "teto de fôlego")


func test_refutar_d6_libera_d7() -> void:  # INT-11
	var m := Caso.motor_em("banha")
	m.perguntar("e a torta?")
	var ev := m.confrontar("D6", "laudo_galo")
	verificar(Caso.tem(ev, Evento.Tipo.ANOTADO, "D7"), "D7 não anotado")
	igual(m.folego("banha"), 8, "fôlego")


func test_erro_custa_credibilidade_e_nao_repete() -> void:  # INT-12, INT-13
	var m := Caso.motor_em("chantilly")
	m.perguntar("almoço")
	var ev := m.confrontar("D2", "bigode_batom")
	igual(m.credibilidade, 4, "verdadeiro contestado custa")
	verificar(Caso.tem_texto(ev, m.suspeito("chantilly")["reservas"][0]), "sem reserva")
	verificar(m.par_falhou("D2", "bigode_batom"), "par não marcado")
	igual(m.confrontar("D2", "bigode_batom").size(), 0, "repetiu o par")
	igual(m.credibilidade, 4, "credibilidade após repetir")
	igual(m.pendente(), false, "INT-14: confronto não chama a IA")


func test_cinco_erros_forcam_acusacao() -> void:  # INT-12, INT-15
	var m := Caso.motor_em("chantilly")
	var ev: Array[Evento] = []
	for prova in ["torta_gelada", "laudo_galo", "garfo_prata", "ketchup_monogramado"]:
		m.confrontar("D1", prova)
	m.perguntar("almoço")
	ev = m.confrontar("D2", "laudo_galo")
	igual(m.credibilidade, 0, "credibilidade")
	igual(m.fase, MotorCaso.ACUSACAO, "fase")
	verificar(Caso.tem(ev, Evento.Tipo.FASE, MotorCaso.ACUSACAO), "sem evento de fase")
	igual(m.confrontar("D1", "bigode_batom").size(), 0, "confrontou depois")
	igual(m.perguntar("oi").status, ResultadoPergunta.Status.RECUSADA, "perguntou depois")
	igual(m.entrar("soluco").size(), 0, "entrou depois")
	igual(m.acusar("banha", {}), "fraco", "ainda pode acusar")


func test_acusacao_so_aceita_provas_possuidas() -> void:  # INT-16, INT-17
	var m := Caso.motor_pronto()
	igual(m.acusar("banha", {"arma": "etiqueta_freezer"}), "", "prova não possuída")
	igual(m.acusar("ninguem", {}), "", "suspeito inexistente")
	igual(m.acusar("banha", {"cor": "laudo_galo"}), "", "categoria inexistente")
	igual(m.fase, MotorCaso.INVESTIGACAO, "fase")
	igual(m.acusar("banha", {"arma": "laudo_galo"}), "fraco", "categoria errada não conta")
	igual(m.fase, MotorCaso.FINAL, "fase final")
	igual(m.acusar("banha", {}), "", "segunda tentativa")


func test_caminho_perfeito() -> void:  # INT-01 a INT-18
	var m := Caso.motor_em("chantilly")
	m.confrontar("D1", "bigode_batom")
	m.entrar("soluco")
	m.confrontar("D3", "garfo_prata")
	m.entrar("banha")
	m.confrontar("D5", "luva_chantilly")
	m.perguntar("o que houve no almoço?")
	m.confrontar("D8", "ketchup_monogramado")
	m.perguntar("e a torta?")
	m.confrontar("D6", "torta_gelada")
	m.confrontar("D7", "etiqueta_freezer")
	igual(m.credibilidade, 5, "credibilidade")
	igual(m.acusar("banha", {"arma": "etiqueta_freezer",
		"oportunidade": "luva_chantilly", "motivo": "caderno_chef"}), "perfeito", "final")


func test_condena_so_com_aberturas() -> void:  # regra 3
	var m := Caso.motor_em("chantilly")
	m.confrontar("D1", "bigode_batom")
	m.entrar("soluco")
	m.confrontar("D3", "garfo_prata")
	igual(m.acusar("banha", {"arma": "etiqueta_freezer",
		"oportunidade": "luva_chantilly"}), "bom", "final")


func test_finais_fraco_e_errado() -> void:  # INT-18
	igual(Caso.motor_pronto().acusar("banha", {}), "fraco", "sem provas")
	igual(Caso.motor_pronto().acusar("soluco", {}), "errado", "inocente")
