extends Tela
## O 3D ocupa a janela e a interface fica por cima (ART-02, ART-03).

const Caderno := preload("res://scenes/caderno.gd")
const SALA := "res://assets/models/sala_interrogatorio.glb"
const DICA_DE_GIRO := "Arraste para girar. Dois cliques voltam à frente."
const HUMOR := {
	"neutro": "calma", "feliz": "alegria", "bravo": "raiva", "triste": "tristeza",
	"nervoso": "nervosismo", "chocado": "choque", "desconfiado": "desconfiança",
	"ofendido": "ofensa",
}
const LETRAS_POR_SEGUNDO := 60.0
const DICAS: Array[String] = [
	"1. Pergunte o que quiser, com as suas palavras.",
	"2. Só vale o que está anotado no caderno.",
	"3. Confronte um depoimento com uma prova que o desminta.",
]
const DELEGADO := "O delegado encerra a investigação. Hora de acusar."

var botoes_suspeito: Dictionary = {}  # id -> Button
var campo: LineEdit
var botao_perguntar: Button
var botao_salao: Button
var botao_acusar: Button
var caderno: Caderno
var conversa: RichTextLabel
var situacao: Label
var voz: Voz
var lupa: Lupa
var dicas: Control
var botao_entendi: Button
var carimbo: Control
var _texto_do_carimbo: String = ""
var _lidas: Dictionary = {}  # id do suspeito -> letras já mostradas
var _letras: float = 0.0
var _fundo: Array[Node] = []  # o que está na parede de trás
var respingo: CPUParticles3D
var suspeito3d: Suspeito3D
var orbita: Orbita
var area_giro: Control

var _nome: Label
var humor: Label
var _folego: Label
var _credibilidade: Label
var _marcas_folego: Marcas
var _marcas_credibilidade: Marcas
var _conversas: Dictionary = {}  # id do suspeito -> linhas


func montar() -> void:
	_montar_3d()
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 16)
	var margem := coluna_com_margem(12)
	margem.add_child(colunas)
	for no: Control in [margem, margem.get_parent(), colunas]:
		no.mouse_filter = MOUSE_FILTER_PASS
	colunas.size_flags_vertical = SIZE_EXPAND_FILL
	var centro := VBoxContainer.new()
	centro.mouse_filter = MOUSE_FILTER_PASS
	centro.size_flags_horizontal = SIZE_EXPAND_FILL
	colunas.add_child(centro)
	var pasta := Folha.new(Folha.Tipo.PASTA)
	pasta.custom_minimum_size.x = 340
	colunas.add_child(pasta)
	var lado := VBoxContainer.new()
	lado.add_theme_constant_override("separation", 6)
	pasta.add_child(lado)

	var ficha := Folha.new(Folha.Tipo.FICHA)
	centro.add_child(ficha)
	var cabecalho := VBoxContainer.new()
	ficha.add_child(cabecalho)
	_nome = Estilo.datilografar(rotulo(cabecalho), 21)
	humor = rotulo(cabecalho)  # UI-08
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 8)
	cabecalho.add_child(topo)
	_folego = Label.new()
	topo.add_child(_folego)
	_marcas_folego = Marcas.new()
	topo.add_child(_marcas_folego)
	var espaco := Control.new()
	espaco.size_flags_horizontal = SIZE_EXPAND_FILL
	topo.add_child(espaco)
	_credibilidade = Label.new()
	topo.add_child(_credibilidade)
	_marcas_credibilidade = Marcas.new()
	topo.add_child(_marcas_credibilidade)
	area_giro = Control.new()  # o suspeito aparece aqui
	area_giro.size_flags_vertical = SIZE_EXPAND_FILL
	area_giro.mouse_default_cursor_shape = CURSOR_DRAG
	area_giro.tooltip_text = DICA_DE_GIRO
	area_giro.gui_input.connect(_ao_arrastar)
	centro.add_child(area_giro)
	var bloco := Folha.new(Folha.Tipo.BLOCO)
	centro.add_child(bloco)
	var rodape := VBoxContainer.new()
	bloco.add_child(rodape)
	conversa = RichTextLabel.new()
	conversa.custom_minimum_size.y = 115
	conversa.scroll_following = true
	conversa.draw.connect(_pautar)
	conversa.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	conversa.gui_input.connect(_ao_clicar_na_conversa)
	conversa.get_v_scroll_bar().value_changed.connect(
		func(_v: float) -> void: conversa.queue_redraw())
	rodape.add_child(conversa)
	situacao = rotulo(rodape)
	var linha := HBoxContainer.new()
	rodape.add_child(linha)
	campo = LineEdit.new()
	campo.size_flags_horizontal = SIZE_EXPAND_FILL
	campo.max_length = MontadorContexto.LIMITE_PERGUNTA
	campo.placeholder_text = "Pergunte o que quiser..."
	campo.text_submitted.connect(func(_t: String) -> void: perguntar())
	linha.add_child(campo)
	botao_perguntar = botao(linha, "Perguntar", perguntar)
	botao_perguntar.autowrap_mode = TextServer.AUTOWRAP_OFF
	rotulo(rodape, "Só vale o que está anotado no caderno.")  # IA-14

	for s: Dictionary in partida.motor.dados()["suspeitos"]:
		var id: String = s["id"]
		botoes_suspeito[id] = botao(lado, s["nome"], escolher.bind(id))
	caderno = Caderno.new()
	caderno.partida = partida
	caderno.size_flags_vertical = SIZE_EXPAND_FILL
	lado.add_child(caderno)
	lupa = Lupa.new()
	add_child(lupa)
	caderno.examinar.connect(func(id: String) -> void: lupa.abrir(partida.motor.prova(id)))
	botao_salao = botao(lado, "Voltar ao salão", func() -> void: ir.emit("salao"))
	botao_acusar = botao(lado, "Acusar", func() -> void: ir.emit("acusacao"))

	_montar_carimbo()
	_montar_dicas()
	partida.eventos.connect(_ao_receber)
	partida.ocupado_mudou.connect(_ao_mudar_ocupado)
	partida.aviso.connect(func(texto: String) -> void: _anotar_linha(texto))
	escolher(partida.motor.dados()["suspeitos"][0]["id"])


func escolher(id: String) -> void:
	if id != partida.motor.suspeito_atual():
		voz.calar()
	partida.entrar(id)
	atualizar()


func perguntar() -> void:
	var texto := campo.text.strip_edges()
	if texto.is_empty() or campo.editable == false:
		return
	campo.clear()
	_anotar_linha("Você: " + texto)
	partida.perguntar(texto)


func atualizar() -> void:
	var motor := partida.motor
	var atual := motor.suspeito_atual()
	var investigando := motor.fase == MotorCaso.INVESTIGACAO
	var ocupado := motor.pendente()
	if not atual.is_empty():
		_mostrar_suspeito(atual)
	_nome.text = "" if atual.is_empty() else "%s, %s" % [
		motor.suspeito(atual)["nome"], motor.suspeito(atual)["papel"]]
	var regras: Dictionary = motor.dados()["regras"]
	if not atual.is_empty():
		# Fôlego gasto e mentiras derrubadas deixam o suspeito mais tenso.
		var gasto := 1.0 - float(motor.folego(atual)) / float(motor.dados()["regras"]["folego_max"])
		for d in motor.depoimentos_de(atual):
			if motor.estado_depoimento(d) == MotorCaso.REFUTADO:
				gasto += 0.25
		suspeito3d.desgaste = clampf(gasto, 0.0, 1.0)
		suspeito3d.esgotar(motor.folego(atual) == 0)
		# Quem soluça, sem fôlego, não para mais.
		voz.soluco_sem_parar(motor.suspeito(atual).get("voz", {}) if motor.folego(atual) == 0 else {})
	var nivel := suspeito3d.tensao()
	humor.text = "Emoção: %s  |  Tensão: %s" % [HUMOR[suspeito3d.emocao],
		"baixa" if nivel < 0.35 else ("média" if nivel < 0.7 else "alta")]
	humor.add_theme_color_override("font_color", Estilo.TINTA if nivel < 0.7 else Estilo.VERMELHO)
	_folego.text = "Fôlego: %d" % motor.folego(atual)
	_marcas_folego.definir(motor.folego(atual), int(regras["folego_max"]))
	_credibilidade.text = "Credibilidade: %d" % motor.credibilidade
	_marcas_credibilidade.definir(motor.credibilidade, int(regras["credibilidade_max"]))
	for id: String in botoes_suspeito:
		botoes_suspeito[id].disabled = ocupado or not investigando or id == atual
	campo.editable = investigando and not ocupado
	botao_perguntar.disabled = not campo.editable
	botao_salao.disabled = ocupado
	botao_acusar.disabled = ocupado
	var espera := "Carregando o modelo..." if partida.servico.provedor.aquecendo else "Pensando..."
	situacao.text = DELEGADO if not investigando else (espera if ocupado else "")
	conversa.clear()
	# add_text não interpreta marcação: o texto da IA aparece como veio.
	for linha: String in _conversas.get(atual, []):
		conversa.add_text(linha + "\n")
	_mostrar_ate(_lidas.get(atual, 0))
	if caderno.is_node_ready():
		caderno.atualizar()


## O texto novo aparece letra a letra; o que já foi lido continua lá (UI-02).
func _mostrar_ate(letras: int) -> void:
	_letras = letras
	conversa.scroll_following = letras >= conversa.get_total_character_count()
	conversa.visible_characters = letras if letras < conversa.get_total_character_count() else -1


func completar_texto() -> void:
	_lidas[partida.motor.suspeito_atual()] = conversa.get_total_character_count()
	conversa.visible_characters = -1
	conversa.scroll_following = true
	conversa.scroll_to_line(maxi(conversa.get_line_count() - 1, 0))


func _ao_clicar_na_conversa(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed \
			and evento.button_index == MOUSE_BUTTON_LEFT:
		completar_texto()


## Carimbo que bate sobre a cena quando algo vai para o caderno (UI-05).
func _montar_carimbo() -> void:
	carimbo = Control.new()
	carimbo.position = Vector2(300, 300)
	carimbo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	carimbo.visible = false
	carimbo.draw.connect(func() -> void:
		Estilo.carimbar(carimbo, _texto_do_carimbo, Vector2.ZERO, 40))
	add_child(carimbo)


func carimbar(texto: String) -> void:
	_texto_do_carimbo = texto
	carimbo.visible = true
	carimbo.modulate.a = 1.0
	carimbo.scale = Vector2.ONE * 1.8
	carimbo.queue_redraw()
	var batida := carimbo.create_tween()
	batida.tween_property(carimbo, "scale", Vector2.ONE, 0.18)
	batida.tween_interval(1.1)
	batida.tween_property(carimbo, "modulate:a", 0.0, 0.4)
	batida.tween_callback(carimbo.hide)


## Três dicas, só na primeira vez (UI-06).
func _montar_dicas() -> void:
	dicas = CenterContainer.new()
	dicas.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dicas.visible = not partida.config.dicas_vistas
	add_child(dicas)
	var folha := Folha.new(Folha.Tipo.BLOCO)
	folha.custom_minimum_size.x = 520
	dicas.add_child(folha)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	folha.add_child(coluna)
	Estilo.datilografar(rotulo(coluna, "Antes de começar"))
	for dica in DICAS:
		rotulo(coluna, dica)
	botao_entendi = botao(coluna, "Entendi", func() -> void:
		dicas.hide()
		partida.config.dicas_vistas = true
		partida.config.salvar())


func _anotar_linha(linha: String) -> void:
	var atual := partida.motor.suspeito_atual()
	if not _conversas.has(atual):
		_conversas[atual] = []
	_conversas[atual].append(linha)
	atualizar()


func _ao_receber(lista: Array[Evento]) -> void:
	var reagiu := false
	for e in lista:
		match e.tipo:
			Evento.Tipo.FALA:
				# A fala de abertura chega antes de a tela trocar o modelo.
				_mostrar_suspeito(e.suspeito)
				# Uma fala neutra no mesmo lote não apaga a reação anterior.
				if not reagiu or e.emocao != "neutro" or e.gesto != "nenhum":
					suspeito3d.reagir(e.emocao, e.gesto)
					Sons.tocar(Sons.DO_GESTO.get(e.gesto, ""))
					reagiu = true
				voz.falar(e.texto, partida.motor.suspeito(e.suspeito).get("voz", {}), e.emocao)
				var emocao := "" if e.emocao == "neutro" else " (%s)" % e.emocao
				_anotar_linha("%s%s: %s" % [
					partida.motor.suspeito(e.suspeito)["nome"], emocao, e.texto])
			Evento.Tipo.ANOTADO:
				carimbar("ANOTADO")
				Sons.tocar("carimbo")
				_anotar_linha("[Anotado no caderno]")
			Evento.Tipo.REFUTADO:
				respingo.restart()
				carimbar("REFUTADO")
				Sons.tocar("torta")
				_anotar_linha("[Mentira derrubada!]")
			Evento.Tipo.PROVA_LIBERADA:
				Sons.tocar("papel")
				_anotar_linha("[Nova prova: %s]" % e.texto)
			Evento.Tipo.CREDIBILIDADE:
				Sons.tocar("erro")
				_anotar_linha("[Você perdeu credibilidade]")
	atualizar()


func _montar_3d() -> void:
	var visor := Visor.new()
	add_child(visor)
	visor.noir()
	Enfeites.sala(visor.tela3d)
	voz = Voz.new()
	add_child(voz)
	# Fora do interrogatório ninguém fala.
	visibility_changed.connect(func() -> void:
		if not visible:
			voz.calar()
			lupa.hide())
	var sala: Node = (load(SALA) as PackedScene).instantiate()
	Suspeito3D.vestir(sala)
	_fundo = sala.find_children("Fundo*", "Node3D", true, false)
	visor.tela3d.add_child(sala)
	suspeito3d = Suspeito3D.new()
	visor.tela3d.add_child(suspeito3d)
	respingo = Particulas.respingo()
	for particulas in [Particulas.poeira(), Particulas.fumaca(), respingo]:
		visor.tela3d.add_child(particulas)
	orbita = Orbita.new(visor.camera)
	visor.tela3d.add_child(orbita)


## Girando para trás, a câmera sai da sala: o que está na parede taparia a vista.
func _process(delta: float) -> void:
	# Com as dicas na frente, a conversa espera.
	if conversa.visible_characters >= 0 and not dicas.visible:
		_letras += delta * LETRAS_POR_SEGUNDO
		conversa.visible_characters = int(_letras)
		_lidas[partida.motor.suspeito_atual()] = int(_letras)
		if _letras >= conversa.get_total_character_count():
			completar_texto()
		else:
			# A rolagem acompanha a letra que está sendo escrita.
			var linha_atual := conversa.get_character_line(maxi(int(_letras) - 1, 0))
			conversa.scroll_to_line(maxi(linha_atual - 2, 0))
	var camera := orbita.get_child(0) as Camera3D
	var dentro := camera.global_position.z > -2.5
	for no: Node3D in _fundo:
		no.visible = dentro


func _mostrar_suspeito(id: String) -> void:
	if suspeito3d.id != id:
		orbita.reiniciar()
	suspeito3d.mostrar(id)


func _ao_arrastar(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.double_click:
		orbita.reiniciar()
	elif evento is InputEventMouseMotion and evento.button_mask & MOUSE_BUTTON_MASK_LEFT:
		orbita.girar(evento.relative)


func _ao_mudar_ocupado(ocupado: bool) -> void:
	if ocupado:
		suspeito3d.animar("pensando")  # UI-03
	elif suspeito3d.animacao == "pensando":
		suspeito3d.animar("parado")
	atualizar()


## Pautas do bloco, acompanhando a rolagem da conversa.
func _pautar() -> void:
	var passo := Estilo.MAO.get_height(Estilo.CORPO) + 3.0
	var y := passo - fmod(conversa.get_v_scroll_bar().value, passo)
	while y < conversa.size.y:
		conversa.draw_line(Vector2(0, y), Vector2(conversa.size.x, y), Estilo.PAUTA, 1.0)
		y += passo
