extends VBoxContainer
## Abas de depoimentos e provas. Um de cada habilita "Confrontar".

signal examinar(id: String)

var botoes_depoimento: Dictionary = {}  # id -> Button
var botoes_prova: Dictionary = {}
var botao_confrontar: Button
var abas: TabContainer
## Ficha com a descrição da pista escolhida.
var descricao: Label
var botao_de_perto: Button
var partida: Tela.PartidaJogo

var _depoimento: String = ""
var _prova: String = ""
var _relida: String = ""
var _lista_depoimentos: VBoxContainer
var _lista_provas: GridContainer
var _ficha: PanelContainer


func _ready() -> void:
	abas = TabContainer.new()
	abas.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(abas)
	_lista_depoimentos = _aba(abas, "Depoimentos")
	var pagina := VBoxContainer.new()
	pagina.name = "Provas"
	abas.add_child(pagina)
	_ficha = PanelContainer.new()
	_ficha.add_theme_stylebox_override("panel", Estilo.cartao(Estilo.PAPEL_CLARO, Estilo.VERMELHO, 2))
	pagina.add_child(_ficha)
	var conteudo := VBoxContainer.new()
	_ficha.add_child(conteudo)
	descricao = Tela.rotulo(conteudo)
	descricao.add_theme_font_size_override("font_size", 20)
	botao_de_perto = Tela.botao(conteudo, "Examinar de perto",
		func() -> void: examinar.emit(_prova))
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pagina.add_child(rolagem)
	_lista_provas = GridContainer.new()
	_lista_provas.columns = 2
	_lista_provas.size_flags_horizontal = SIZE_EXPAND_FILL
	_lista_provas.add_theme_constant_override("h_separation", 8)
	_lista_provas.add_theme_constant_override("v_separation", 8)
	rolagem.add_child(_lista_provas)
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
		var b := _item(_lista_provas, p["nome"], grupo_provas, _prova == id)
		Polaroid.vestir(b, id)
		b.add_theme_constant_override("icon_max_width", 68)
		b.toggled.connect(_escolher_prova.bind(id))
		b.pressed.connect(_ler_prova.bind(id))
		if not motor.derrubados_por(id).is_empty():
			b.draw.connect(_marcar_usada.bind(b))  # UI-12
		botoes_prova[id] = b
	_ficha.visible = botoes_prova.has(_prova)
	# A ficha aberta ganha a anotação assim que a prova derruba um depoimento.
	if _ficha.visible and descricao.text != _texto_da_prova(_prova):
		Polaroid.completar(descricao)
		descricao.text = _texto_da_prova(_prova)
	_atualizar_botao()


## Depoimento derrubado: riscos de lápis vermelho e o carimbo.
func _riscar(b: Button) -> void:
	var cor := Color(Estilo.VERMELHO, 0.55)
	b.draw_line(Vector2(8, b.size.y * 0.30), Vector2(b.size.x - 8, b.size.y * 0.22), cor, 2.0)
	b.draw_line(Vector2(8, b.size.y * 0.36), Vector2(b.size.x - 8, b.size.y * 0.29), cor, 2.0)
	Estilo.carimbar(b, "REFUTADO", Vector2(b.size.x - 90, b.size.y - 26), 20)


func _marcar_usada(b: Button) -> void:
	Estilo.carimbar(b, "USADA", Vector2(b.size.x - 70, 24), 20)


## Primeiras palavras da fala, para a ficha não empurrar as fotos para fora.
func _comeco(fala: String) -> String:
	return " ".join(fala.split(" ").slice(0, 4)).trim_suffix(",").trim_suffix(".")


func _texto_da_prova(id: String) -> String:
	var motor := partida.motor
	var texto: String = motor.prova(id)["descricao"]
	for id_depoimento in motor.derrubados_por(id):
		var d := motor.depoimento(id_depoimento)
		texto += "\nDesmentiu: “%s…”" % _comeco(d["texto"])
	return texto


func confrontar() -> void:
	partida.confrontar(_depoimento, _prova)


func _escolher_depoimento(ligado: bool, id: String) -> void:
	if ligado:
		_depoimento = id
		_atualizar_botao()


func _escolher_prova(ligado: bool, id: String) -> void:
	if ligado:
		_prova = id
		_ficha.visible = true
		Polaroid.revelar(descricao, _texto_da_prova(id))
		_atualizar_botao()


## Clicar de novo na mesma foto mostra o texto inteiro.
func _ler_prova(id: String) -> void:
	if _prova == id and _relida == id:
		Polaroid.completar(descricao)
	_relida = id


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
