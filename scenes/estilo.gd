class_name Estilo
extends RefCounted
## Dossiê de detetive: fichas, bloco de notas e pasta (UI-07).

const MAO := preload("res://assets/fonts/PatrickHand-Regular.ttf")
const MAQUINA := preload("res://assets/fonts/SpecialElite-Regular.ttf")

const TINTA := Color(0.16, 0.13, 0.20)
const TINTA_FRACA := Color(0.16, 0.13, 0.20, 0.70)
const PAPEL := Color(0.97, 0.94, 0.84)
const PAPEL_CLARO := Color(1.0, 0.98, 0.91)
const POSTIT := Color(1.0, 0.88, 0.40)
const PASTA := Color(0.80, 0.65, 0.42)
const PAUTA := Color(0.30, 0.50, 0.75, 0.35)
const VERMELHO := Color(0.70, 0.12, 0.14)

const CORPO := 22
const TITULO := 30


static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = MAO
	t.default_font_size = CORPO  # UI-01

	t.set_color("font_color", "Label", TINTA)
	t.set_color("default_color", "RichTextLabel", TINTA)
	t.set_constant("line_separation", "RichTextLabel", 3)

	for tipo in ["Button", "OptionButton"]:
		t.set_stylebox("normal", tipo, cartao(PAPEL_CLARO, VERMELHO, 2))
		t.set_stylebox("hover", tipo, cartao(Color.WHITE, VERMELHO, 4))
		t.set_stylebox("pressed", tipo, cartao(POSTIT, VERMELHO, 1))
		t.set_stylebox("hover_pressed", tipo, cartao(POSTIT, VERMELHO, 3))
		t.set_stylebox("disabled", tipo, cartao(Color(0.86, 0.82, 0.73), TINTA_FRACA, 0))
		t.set_stylebox("focus", tipo, StyleBoxEmpty.new())
		for cor in ["font_color", "font_hover_color", "font_pressed_color",
				"font_focus_color", "font_hover_pressed_color"]:
			t.set_color(cor, tipo, TINTA)
		t.set_color("font_disabled_color", tipo, TINTA_FRACA)

	for cor in ["font_color", "font_hover_color", "font_pressed_color",
			"font_focus_color", "font_hover_pressed_color"]:
		t.set_color(cor, "CheckBox", TINTA)
	for estado in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		t.set_stylebox(estado, "CheckBox", StyleBoxEmpty.new())
	for icone in ["checked", "unchecked"]:
		t.set_icon(icone, "CheckBox", _caixa(icone == "checked"))

	var linha := StyleBoxFlat.new()
	linha.bg_color = PAPEL_CLARO
	linha.border_color = TINTA_FRACA
	linha.border_width_bottom = 2
	linha.set_content_margin_all(6)
	t.set_stylebox("normal", "LineEdit", linha)
	t.set_stylebox("read_only", "LineEdit", linha)
	t.set_stylebox("focus", "LineEdit", StyleBoxEmpty.new())
	t.set_color("font_color", "LineEdit", TINTA)
	t.set_color("font_uneditable_color", "LineEdit", TINTA_FRACA)
	t.set_color("font_placeholder_color", "LineEdit", TINTA_FRACA)
	t.set_color("caret_color", "LineEdit", TINTA)

	var aba := cartao(PAPEL_CLARO, VERMELHO, 0)
	var aba_apagada := cartao(Color(0.70, 0.57, 0.36), TINTA_FRACA, 0)
	t.set_stylebox("tab_selected", "TabContainer", aba)
	t.set_stylebox("tab_hovered", "TabContainer", aba_apagada)
	t.set_stylebox("tab_unselected", "TabContainer", aba_apagada)
	t.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
	t.set_stylebox("panel", "TabContainer", StyleBoxEmpty.new())
	for cor in ["font_selected_color", "font_unselected_color", "font_hovered_color"]:
		t.set_color(cor, "TabContainer", TINTA)

	t.set_stylebox("panel", "PopupMenu", cartao(PAPEL_CLARO, VERMELHO, 4))
	t.set_stylebox("hover", "PopupMenu", cartao(POSTIT, VERMELHO, 0))
	t.set_color("font_color", "PopupMenu", TINTA)
	t.set_color("font_hover_color", "PopupMenu", TINTA)
	t.set_stylebox("panel", "TooltipPanel", cartao(POSTIT, TINTA_FRACA, 2))
	t.set_color("font_color", "TooltipLabel", TINTA)
	return t


## Ficha pautada: papel, faixa vermelha em cima e uma sombra.
static func cartao(cor: Color, faixa: Color, sombra: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.border_color = faixa
	s.border_width_top = 3
	s.set_corner_radius_all(2)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 4
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = sombra
	s.shadow_offset = Vector2(sombra, sombra) * 0.5
	return s


## Título datilografado.
static func datilografar(rotulo: Label, tamanho: int = TITULO) -> Label:
	rotulo.add_theme_font_override("font", MAQUINA)
	rotulo.add_theme_font_size_override("font_size", tamanho)
	return rotulo


## Carimbo inclinado, desenhado por cima de um controle.
static func carimbar(no: CanvasItem, texto: String, centro: Vector2, tamanho: int) -> void:
	var largura := MAQUINA.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	var caixa := Rect2(-largura / 2.0 - 12, -tamanho * 0.9, largura + 24, tamanho * 1.4)
	var cor := Color(VERMELHO, 0.8)
	no.draw_set_transform(centro, -0.18)
	no.draw_rect(caixa, cor, false, 3.0)
	no.draw_string(MAQUINA, Vector2(-largura / 2.0, tamanho * 0.15), texto,
		HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
	no.draw_set_transform(Vector2.ZERO)


static func _caixa(marcada: bool) -> ImageTexture:
	var imagem := Image.create_empty(20, 20, false, Image.FORMAT_RGBA8)
	imagem.fill(TINTA)
	imagem.fill_rect(Rect2i(2, 2, 16, 16), PAPEL_CLARO)
	if marcada:
		for i in range(5, 15):
			imagem.fill_rect(Rect2i(i, i, 2, 2), VERMELHO)
			imagem.fill_rect(Rect2i(19 - i, i, 2, 2), VERMELHO)
	return ImageTexture.create_from_image(imagem)
