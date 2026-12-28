extends Control
## Configuração da IA (IA-07, IA-16).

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

	Estilo.datilografar(_rotulo(coluna, "Configurar IA"), 26)
	_rotulo(coluna, AVISO).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caixa_sem_ia = CheckBox.new()
	caixa_sem_ia.text = "Jogar sem IA"
	caixa_sem_ia.button_pressed = config.sem_ia
	coluna.add_child(caixa_sem_ia)
	_rotulo(coluna, "Endereço (base_url)")
	campo_url = _campo(coluna, config.base_url, "https://api.openai.com/v1")
	_rotulo(coluna, "Modelo")
	campo_modelo = _campo(coluna, config.modelo, "nome de um modelo pequeno")
	_rotulo(coluna, "Chave")
	campo_chave = _campo(coluna, config.chave_salva, "deixe vazio em servidor local")
	campo_chave.secret = true  # IA-05

	caixa_tremor = CheckBox.new()
	caixa_tremor.text = "Reduzir o tremor da imagem"
	caixa_tremor.button_pressed = config.reduzir_tremor
	coluna.add_child(caixa_tremor)

	botao_testar = _botao(coluna, "Testar conexão", testar)
	situacao = _rotulo(coluna, "")
	situacao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_botao(coluna, "Salvar e voltar", salvar)
	_botao(coluna, "Voltar sem salvar", func() -> void: fechada.emit())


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
			situacao.text = "Use um endereço https:// (http só em localhost ou 127.0.0.1)."
			return
		if campo_modelo.text.strip_edges().is_empty():
			situacao.text = "Informe o modelo ou marque \"Jogar sem IA\"."
			return
	config.base_url = url
	config.modelo = campo_modelo.text.strip_edges()
	config.chave_salva = campo_chave.text.strip_edges()
	config.sem_ia = caixa_sem_ia.button_pressed
	config.reduzir_tremor = caixa_tremor.button_pressed
	Ps1.reduzir_tremor(config.reduzir_tremor)
	if config.salvar() != OK:
		situacao.text = "Não foi possível salvar a configuração."
		return
	fechada.emit()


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
