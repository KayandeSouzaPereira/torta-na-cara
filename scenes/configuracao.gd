extends Control
## Configuração em abas: IA (IA-07, IA-16), vídeo e áudio (UI-10).

signal fechada

const AVISO := "Com a IA ligada, as perguntas que você digitar são enviadas ao serviço escolhido.\nA chave fica salva em texto puro no arquivo de configuração deste computador.\nA variável de ambiente DETETIVE_IA_CHAVE, se existir, vale no lugar dela."
const MENSAGENS := {
	ProvedorIA.Erro.NENHUM: "Conexão funcionando.",
	ProvedorIA.Erro.REDE: "Não foi possível conectar. Confira o endereço.",
	ProvedorIA.Erro.TEMPO: "O serviço demorou demais.",
	ProvedorIA.Erro.CHAVE: "Chave recusada. Confira nas configurações.",
	ProvedorIA.Erro.SERVICO: "O serviço recusou o pedido. Confira o endereço e o modelo.",
}

var config: Config

var campo_url: LineEdit
var campo_modelo: LineEdit
var campo_chave: LineEdit
var caixa_sem_ia: CheckBox
var caixa_tremor: CheckBox
var caixa_tela_cheia: CheckBox
var caixa_vsync: CheckBox
var caixa_voz: CheckBox
var barra_volume: HSlider
var botao_exemplo: Button
var abas: TabContainer
var _voz: Voz
var botao_testar: Button
var situacao: Label


func _ready() -> void:
	if config == null:
		config = Config.new()
		config.carregar()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(Mesa.new())
	var meio := CenterContainer.new()
	meio.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(meio)
	var folha := Folha.new(Folha.Tipo.BLOCO)
	folha.custom_minimum_size.x = 880
	meio.add_child(folha)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 5)
	folha.add_child(coluna)

	Estilo.datilografar(_rotulo(coluna, "Configuração"), 26)
	abas = TabContainer.new()
	abas.use_hidden_tabs_for_min_size = true  # a folha não pula ao trocar de aba
	coluna.add_child(abas)
	_aba_ia(_aba("IA"))
	_aba_video(_aba("Vídeo"))
	_aba_audio(_aba("Áudio"))
	_botao(coluna, "Salvar e voltar", salvar)
	_botao(coluna, "Voltar sem salvar", voltar)


func _aba_ia(pagina: VBoxContainer) -> void:
	_rotulo(pagina, AVISO).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caixa_sem_ia = _caixa(pagina, "Jogar sem IA", config.sem_ia)
	_rotulo(pagina, "Endereço (base_url)")
	campo_url = _campo(pagina, config.base_url, "https://api.openai.com/v1")
	_rotulo(pagina, "Modelo")
	campo_modelo = _campo(pagina, config.modelo, "nome de um modelo pequeno")
	_rotulo(pagina, "Chave")
	campo_chave = _campo(pagina, config.chave_salva, "deixe vazio em servidor local")
	campo_chave.secret = true  # IA-05
	botao_testar = _botao(pagina, "Testar conexão", testar)
	situacao = _rotulo(pagina, "")
	situacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _aba_video(pagina: VBoxContainer) -> void:
	caixa_tela_cheia = _caixa(pagina, "Tela cheia", config.tela_cheia)
	caixa_vsync = _caixa(pagina, "Sincronização vertical (evita a imagem rasgada)", config.vsync)
	caixa_tremor = _caixa(pagina, "Reduzir o tremor da imagem", config.reduzir_tremor)


func _aba_audio(pagina: VBoxContainer) -> void:
	var volume := _rotulo(pagina, "")
	barra_volume = HSlider.new()
	barra_volume.max_value = 100
	barra_volume.step = 5
	var mostrar := func(v: float) -> void: volume.text = "Volume: %d%%" % roundi(v)
	barra_volume.value_changed.connect(mostrar)
	barra_volume.value = config.volume * 100.0
	mostrar.call(barra_volume.value)
	pagina.add_child(barra_volume)
	caixa_voz = _caixa(pagina, "Voz dos suspeitos", config.voz_ligada)
	_voz = Voz.new()
	add_child(_voz)
	botao_exemplo = _botao(pagina, "Ouvir um exemplo", ouvir)


## Toca no volume escolhido, mesmo antes de salvar.
func ouvir() -> void:
	Config.aplicar_volume(barra_volume.value / 100.0)
	Voz.ligada = caixa_voz.button_pressed
	_voz.falar("Um, dois, três. Testando o som!", {"tom": 220.0}, "neutro")


func voltar() -> void:
	config.aplicar()  # desfaz o que o exemplo mudou
	fechada.emit()


func testar() -> void:
	var url := campo_url.text.strip_edges()
	if not Config.url_permitida(url):
		situacao.text = "Use um endereço https:// (http só em localhost ou 127.0.0.1)."
		return
	var rascunho := Config.new(config.caminho)
	rascunho.chave_salva = campo_chave.text
	botao_testar.disabled = true
	situacao.text = "Testando..."
	var provedor := ProvedorHTTP.new(self, url, campo_modelo.text.strip_edges(), rascunho.chave())
	var retorno: ProvedorIA.Retorno = await provedor.gerar(
		[{"role": "user", "content": "Responda só com a palavra: ok"}] as Array[Dictionary])
	situacao.text = MENSAGENS[retorno.erro]
	botao_testar.disabled = false


func salvar() -> void:
	var url := campo_url.text.strip_edges()
	if not caixa_sem_ia.button_pressed:
		if not Config.url_permitida(url):
			abas.current_tab = 0
			situacao.text = "Use um endereço https:// (http só em localhost ou 127.0.0.1)."
			return
		if campo_modelo.text.strip_edges().is_empty():
			abas.current_tab = 0
			situacao.text = "Informe o modelo ou marque \"Jogar sem IA\"."
			return
	config.base_url = url
	config.modelo = campo_modelo.text.strip_edges()
	config.chave_salva = campo_chave.text.strip_edges()
	config.sem_ia = caixa_sem_ia.button_pressed
	config.reduzir_tremor = caixa_tremor.button_pressed
	config.tela_cheia = caixa_tela_cheia.button_pressed
	config.vsync = caixa_vsync.button_pressed
	config.volume = barra_volume.value / 100.0
	config.voz_ligada = caixa_voz.button_pressed
	config.aplicar()
	if config.salvar() != OK:
		situacao.text = "Não foi possível salvar a configuração."
		return
	fechada.emit()


func _aba(nome: String) -> VBoxContainer:
	var pagina := VBoxContainer.new()
	pagina.name = nome
	pagina.add_theme_constant_override("separation", 5)
	abas.add_child(pagina)
	return pagina


func _caixa(pai: Control, texto: String, marcada: bool) -> CheckBox:
	var caixa := CheckBox.new()
	caixa.text = texto
	caixa.button_pressed = marcada
	pai.add_child(caixa)
	return caixa


func _rotulo(pai: Control, texto: String) -> Label:
	var r := Label.new()
	r.text = texto
	pai.add_child(r)
	return r


func _campo(pai: Control, texto: String, dica: String) -> LineEdit:
	var c := LineEdit.new()
	c.text = texto
	c.placeholder_text = dica
	pai.add_child(c)
	return c


func _botao(pai: Control, texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.pressed.connect(acao)
	pai.add_child(b)
	return b
