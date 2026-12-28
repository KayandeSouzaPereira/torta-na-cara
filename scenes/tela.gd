class_name Tela
extends Control
## Base das telas: monta a interface por código e pede a troca de tela.

signal ir(tela: String)

const PartidaJogo := preload("res://src/partida.gd")

var partida: PartidaJogo


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	montar()


func montar() -> void:
	pass


## Chamada sempre que a tela volta a aparecer.
func atualizar() -> void:
	pass


func coluna_com_margem(margem: int = 32) -> VBoxContainer:
	var caixa := MarginContainer.new()
	caixa.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		caixa.add_theme_constant_override("margin_" + lado, margem)
	add_child(caixa)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	caixa.add_child(coluna)
	return coluna


## Mesa de madeira com uma folha no meio. Devolve a coluna de dentro da folha.
func folha_na_mesa(tipo: Folha.Tipo, largura: int) -> VBoxContainer:
	add_child(Mesa.new())
	var meio := CenterContainer.new()
	meio.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(meio)
	var folha := Folha.new(tipo)
	folha.custom_minimum_size.x = largura
	meio.add_child(folha)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 8)
	folha.add_child(coluna)
	return coluna


static func rotulo(pai: Control, texto: String = "") -> Label:
	var r := Label.new()
	r.text = texto
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pai.add_child(r)
	return r


static func botao(pai: Control, texto: String, acao: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = texto
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if acao.is_valid():
		b.pressed.connect(acao)
	pai.add_child(b)
	return b


static func esvaziar(no: Node) -> void:
	for filho in no.get_children():
		no.remove_child(filho)
		filho.queue_free()
