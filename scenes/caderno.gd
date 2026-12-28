extends VBoxContainer
## Abas de depoimentos e provas. Um de cada habilita "Confrontar".

var botoes_depoimento: Dictionary = {}  # id -> Button
var botoes_prova: Dictionary = {}
var botao_confrontar: Button
var abas: TabContainer
var partida: Tela.PartidaJogo

var _depoimento: String = ""
var _prova: String = ""
var _lista_depoimentos: VBoxContainer
var _lista_provas: VBoxContainer


func _ready() -> void:
	abas = TabContainer.new()
	abas.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(abas)
	_lista_depoimentos = _aba(abas, "Depoimentos")
	_lista_provas = _aba(abas, "Provas")
	botao_confrontar = Tela.botao(self, "Confrontar", confrontar)
	atualizar()


func atualizar() -> void:
	var motor := partida.motor
	Tela.esvaziar(_lista_depoimentos)
	Tela.esvaziar(_lista_provas)
	botoes_depoimento = {}
	botoes_prova = {}
	var grupo_depoimentos := ButtonGroup.new()
	for id in motor.depoimentos_de(motor.suspeito_atual()):
		var d := motor.depoimento(id)
		var texto: String = d["texto"]
		var refutado := motor.estado_depoimento(id) == MotorCaso.REFUTADO
		if refutado:
			texto = "REFUTADO: %s\n→ %s" % [texto, d["ao_refutar"]["fala"]]
		var b := _item(_lista_depoimentos, texto, grupo_depoimentos, _depoimento == id)
		b.disabled = refutado
		if refutado:
			b.draw.connect(_riscar.bind(b))  # UI-05
		b.toggled.connect(_escolher_depoimento.bind(id))
		botoes_depoimento[id] = b
	var grupo_provas := ButtonGroup.new()
	for id in motor.provas():
		var p := motor.prova(id)
		var b := _item(_lista_provas, "%s: %s" % [p["nome"], p["descricao"]],
			grupo_provas, _prova == id)
		b.toggled.connect(_escolher_prova.bind(id))
		botoes_prova[id] = b
	_atualizar_botao()


## Depoimento derrubado: riscos de lápis vermelho e o carimbo.
func _riscar(b: Button) -> void:
	var cor := Color(Estilo.VERMELHO, 0.55)
	b.draw_line(Vector2(8, b.size.y * 0.30), Vector2(b.size.x - 8, b.size.y * 0.22), cor, 2.0)
	b.draw_line(Vector2(8, b.size.y * 0.36), Vector2(b.size.x - 8, b.size.y * 0.29), cor, 2.0)
	Estilo.carimbar(b, "REFUTADO", Vector2(b.size.x - 90, b.size.y - 26), 20)


func confrontar() -> void:
	partida.confrontar(_depoimento, _prova)


func _escolher_depoimento(ligado: bool, id: String) -> void:
	if ligado:
		_depoimento = id
		_atualizar_botao()


func _escolher_prova(ligado: bool, id: String) -> void:
	if ligado:
		_prova = id
		_atualizar_botao()


func _atualizar_botao() -> void:
	var motor := partida.motor
	botao_confrontar.disabled = motor.fase != MotorCaso.INVESTIGACAO or motor.pendente() \
		or not botoes_depoimento.has(_depoimento) or botoes_depoimento[_depoimento].disabled \
		or not botoes_prova.has(_prova) or motor.par_falhou(_depoimento, _prova)


func _aba(abas: TabContainer, nome: String) -> VBoxContainer:
	var rolagem := ScrollContainer.new()
	rolagem.name = nome
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	abas.add_child(rolagem)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 8)
	rolagem.add_child(lista)
	return lista


func _item(pai: Control, texto: String, grupo: ButtonGroup, marcado: bool) -> Button:
	var b := Tela.botao(pai, texto)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.toggle_mode = true
	b.button_group = grupo
	b.button_pressed = marcado
	return b
