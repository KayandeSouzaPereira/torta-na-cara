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
	if caderno.is_node_ready():
		caderno.atualizar()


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
					reagiu = true
				voz.falar(e.texto, partida.motor.suspeito(e.suspeito).get("voz", {}), e.emocao)
				var emocao := "" if e.emocao == "neutro" else " (%s)" % e.emocao
				_anotar_linha("%s%s: %s" % [
					partida.motor.suspeito(e.suspeito)["nome"], emocao, e.texto])
			Evento.Tipo.ANOTADO:
				_anotar_linha("[Anotado no caderno]")
			Evento.Tipo.REFUTADO:
				respingo.restart()
				_anotar_linha("[Mentira derrubada!]")
			Evento.Tipo.PROVA_LIBERADA:
				_anotar_linha("[Nova prova: %s]" % e.texto)
			Evento.Tipo.CREDIBILIDADE:
				_anotar_linha("[Você perdeu credibilidade]")
	atualizar()


func _montar_3d() -> void:
	var visor := Visor.new()
	add_child(visor)
	visor.noir()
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
func _process(_delta: float) -> void:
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
