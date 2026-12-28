extends Tela
## Um cubo faz o papel do suspeito até a etapa 2.

const Caderno := preload("res://scenes/caderno.gd")
const DELEGADO := "O delegado encerra a investigação. Hora de acusar."

var botoes_suspeito: Dictionary = {}  # id -> Button
var campo: LineEdit
var botao_perguntar: Button
var botao_salao: Button
var botao_acusar: Button
var caderno: Caderno
var conversa: RichTextLabel
var situacao: Label

var _cubo: MeshInstance3D
var _nome: Label
var _folego: Label
var _credibilidade: Label
var _conversas: Dictionary = {}  # id do suspeito -> linhas


func montar() -> void:
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 16)
	coluna_com_margem(12).add_child(colunas)
	colunas.size_flags_vertical = SIZE_EXPAND_FILL
	var centro := VBoxContainer.new()
	centro.size_flags_horizontal = SIZE_EXPAND_FILL
	colunas.add_child(centro)
	var lado := VBoxContainer.new()
	lado.custom_minimum_size.x = 340
	colunas.add_child(lado)

	_nome = rotulo(centro)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 32)
	centro.add_child(topo)
	_folego = Label.new()
	topo.add_child(_folego)
	_credibilidade = Label.new()
	topo.add_child(_credibilidade)
	_montar_cubo(centro)
	conversa = RichTextLabel.new()
	conversa.size_flags_vertical = SIZE_EXPAND_FILL
	conversa.scroll_following = true
	centro.add_child(conversa)
	situacao = rotulo(centro)
	var linha := HBoxContainer.new()
	centro.add_child(linha)
	campo = LineEdit.new()
	campo.size_flags_horizontal = SIZE_EXPAND_FILL
	campo.max_length = MontadorContexto.LIMITE_PERGUNTA
	campo.placeholder_text = "Pergunte o que quiser..."
	campo.text_submitted.connect(func(_t: String) -> void: perguntar())
	linha.add_child(campo)
	botao_perguntar = botao(linha, "Perguntar", perguntar)
	botao_perguntar.autowrap_mode = TextServer.AUTOWRAP_OFF
	rotulo(centro, "Só vale o que está anotado no caderno.")  # IA-14

	for s: Dictionary in partida.motor.dados()["suspeitos"]:
		var id: String = s["id"]
		botoes_suspeito[id] = botao(lado, s["nome"], escolher.bind(id))
	caderno = Caderno.new()
	caderno.partida = partida
	caderno.size_flags_vertical = SIZE_EXPAND_FILL
	lado.add_child(caderno)
	botao_salao = botao(lado, "Voltar ao salão", func() -> void: ir.emit("salao"))
	botao_acusar = botao(lado, "Acusar", func() -> void: ir.emit("acusacao"))

	partida.eventos.connect(_ao_receber)
	partida.ocupado_mudou.connect(func(_o: bool) -> void: atualizar())
	partida.aviso.connect(func(texto: String) -> void: _anotar_linha(texto))
	escolher(partida.motor.dados()["suspeitos"][0]["id"])


func _process(delta: float) -> void:
	if _cubo:
		_cubo.rotate_y(delta * (4.0 if partida.motor.pendente() else 0.6))


func escolher(id: String) -> void:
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
	_nome.text = "" if atual.is_empty() else "%s, %s" % [
		motor.suspeito(atual)["nome"], motor.suspeito(atual)["papel"]]
	_folego.text = "Fôlego: %d" % motor.folego(atual)
	_credibilidade.text = "Credibilidade: %d" % motor.credibilidade
	for id: String in botoes_suspeito:
		botoes_suspeito[id].disabled = ocupado or not investigando or id == atual
	campo.editable = investigando and not ocupado
	botao_perguntar.disabled = not campo.editable
	botao_salao.disabled = ocupado
	botao_acusar.disabled = ocupado
	situacao.text = DELEGADO if not investigando else ("Pensando..." if ocupado else "")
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
	for e in lista:
		match e.tipo:
			Evento.Tipo.FALA:
				var emocao := "" if e.emocao == "neutro" else " (%s)" % e.emocao
				_anotar_linha("%s%s: %s" % [
					partida.motor.suspeito(e.suspeito)["nome"], emocao, e.texto])
			Evento.Tipo.ANOTADO:
				_anotar_linha("[Anotado no caderno]")
			Evento.Tipo.REFUTADO:
				_anotar_linha("[Mentira derrubada!]")
			Evento.Tipo.PROVA_LIBERADA:
				_anotar_linha("[Nova prova: %s]" % e.texto)
			Evento.Tipo.CREDIBILIDADE:
				_anotar_linha("[Você perdeu credibilidade]")
	atualizar()


func _montar_cubo(pai: Control) -> void:
	var moldura := SubViewportContainer.new()
	moldura.stretch = true
	moldura.custom_minimum_size = Vector2(320, 240)
	moldura.size_flags_horizontal = SIZE_SHRINK_CENTER
	pai.add_child(moldura)
	var tela3d := SubViewport.new()
	tela3d.own_world_3d = true
	moldura.add_child(tela3d)
	_cubo = MeshInstance3D.new()
	_cubo.mesh = BoxMesh.new()
	_cubo.rotation.x = 0.4
	tela3d.add_child(_cubo)
	var camera := Camera3D.new()
	camera.position.z = 2.5
	tela3d.add_child(camera)
	var luz := DirectionalLight3D.new()
	luz.rotation = Vector3(-0.7, 0.6, 0.0)
	tela3d.add_child(luz)
