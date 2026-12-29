extends Tela
## O salão em 3D, de câmera fixa, com os pontos de prova clicáveis (T08, INT-02, ART-20).
## Onde cada prova fica vem do campo `no_salao` do caso.

const CENA := "res://assets/models/cena_do_crime.glb"
const ALVO := Vector3(0.0, 0.4, -1.4)
const DISTANCIA := 13.5
const INCLINACAO := -0.55
## Sobe a cena na janela, para o bloco de baixo não tapar os pontos.
const DESVIO := -1.5
## Maior lado de uma pista pousada no chão.
const TAMANHO_DA_PISTA := 1.0
const LADO_DO_PONTO := 46.0

var botoes_ponto: Dictionary = {}  # id da prova -> Button
var botao_interrogar: Button
var botao_titulo: Button
var botao_fatos: Button
var achado: Label
var contagem: Label
var polaroid: PanelContainer
var foto: Visualizador
var visor: Visor

var _pontos: Dictionary = {}  # id -> posição no salão
var _tempo: float = 0.0


func montar() -> void:
	_montar_cena()

	var bloco := Folha.new(Folha.Tipo.BLOCO)
	bloco.position = Vector2(12, 500)
	bloco.size = Vector2(936, 208)
	add_child(bloco)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 14)
	bloco.add_child(linha)
	polaroid = PanelContainer.new()
	polaroid.add_theme_stylebox_override("panel", Polaroid.moldura(Color.WHITE, 4))
	polaroid.size_flags_vertical = SIZE_SHRINK_CENTER
	polaroid.visible = false
	linha.add_child(polaroid)
	foto = Visualizador.new(160, 2)
	polaroid.add_child(foto)
	achado = rotulo(linha)
	achado.size_flags_horizontal = SIZE_EXPAND_FILL
	var acoes := VBoxContainer.new()
	acoes.custom_minimum_size.x = 210
	acoes.alignment = BoxContainer.ALIGNMENT_END
	linha.add_child(acoes)
	contagem = rotulo(acoes)
	contagem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Estilo.datilografar(contagem, 20)
	botao_fatos = botao(acoes, "Fatos do caso", mostrar_fatos)
	botao_interrogar = botao(acoes, "Interrogar", func() -> void: ir.emit("interrogatorio"))
	botao_titulo = botao(acoes, "Abandonar e voltar ao título",
		func() -> void: ir.emit("titulo"))
	mostrar_fatos()
	atualizar()


## O que todo mundo já sabe, no bloco de baixo.
func mostrar_fatos() -> void:
	polaroid.visible = false
	var linhas: PackedStringArray = []
	for fato: String in partida.motor.dados()["fatos_publicos"]:
		linhas.append("- " + fato)
	Polaroid.completar(achado)
	achado.text = "\n".join(linhas)
	achado.add_theme_font_size_override("font_size", 20)


func examinar(id: String) -> void:
	partida.coletar_prova(id)
	var prova := partida.motor.prova(id)
	foto.mostrar(id)
	polaroid.visible = Visualizador.existe(id)
	achado.remove_theme_font_size_override("font_size")
	Polaroid.revelar(achado, "%s: %s" % [prova["nome"], prova["descricao"]])
	Sons.tocar("papel")
	atualizar()


func atualizar() -> void:
	var achadas := partida.motor.provas()
	var total := 0
	for id: String in botoes_ponto:
		var b: Button = botoes_ponto[id]
		var examinado := id in achadas
		# Estado em texto, não só em cor (UI-04).
		b.text = "ok" if examinado else "?"
		b.tooltip_text = partida.motor.prova(id)["nome"] if examinado else "Examinar"
		total += int(examinado)
	contagem.text = "Salão: %d de %d pistas" % [total, botoes_ponto.size()]
	botao_interrogar.visible = partida.motor.provas_iniciais_coletadas()


## Os marcadores acompanham o ponto na tela e balançam para chamar o olho.
func _process(delta: float) -> void:
	_tempo += delta
	var i := 0
	for id: String in botoes_ponto:
		var b: Button = botoes_ponto[id]
		var na_tela: Vector2 = visor.camera.unproject_position(
			_pontos[id] + Vector3(0, TAMANHO_DA_PISTA, 0)) * Visor.AMPLIACAO
		var balanco := 0.0 if b.text == "ok" else sin(_tempo * 3.0 + i) * 4.0
		b.position = na_tela - b.size / 2.0 + Vector2(0, balanco)
		i += 1


func _montar_cena() -> void:
	visor = Visor.new()
	add_child(visor)
	var cena: Node = (load(CENA) as PackedScene).instantiate()
	Suspeito3D.vestir(cena)
	visor.tela3d.add_child(cena)
	Enfeites.salao(visor.tela3d)
	visor.camera.rotation.x = INCLINACAO
	visor.camera.position = ALVO + Vector3(0, -sin(INCLINACAO), cos(INCLINACAO)) * DISTANCIA
	visor.camera.v_offset = DESVIO

	for prova: Dictionary in partida.motor.dados()["provas"]:
		if not prova["inicial"]:
			continue
		var id: String = prova["id"]
		var onde: Array = prova["no_salao"]
		_pontos[id] = Vector3(onde[0], onde[1], onde[2])
		_pousar(id)
		var b := Button.new()
		b.size = Vector2(LADO_DO_PONTO, LADO_DO_PONTO)
		b.custom_minimum_size = b.size
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(examinar.bind(id))
		add_child(b)
		botoes_ponto[id] = b


## A pista em 3D no seu lugar, apoiada no ponto.
func _pousar(id: String) -> void:
	if not Visualizador.existe(id):
		return
	var modelo: Node3D = (load(Visualizador.CAMINHO % id) as PackedScene).instantiate()
	Suspeito3D.vestir(modelo)
	var caixa := Visualizador.caixa_de(modelo)
	var escala := TAMANHO_DA_PISTA / maxf(caixa.size.x, maxf(caixa.size.y, caixa.size.z))
	modelo.scale = Vector3.ONE * escala
	modelo.position = _pontos[id] - Vector3(caixa.get_center().x, caixa.position.y,
		caixa.get_center().z) * escala
	visor.tela3d.add_child(modelo)
