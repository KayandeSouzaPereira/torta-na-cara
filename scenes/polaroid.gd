class_name Polaroid
extends RefCounted
## Foto de cada pista, com a descrição que se revela ao clicar (ART-16, UI-09).

const PASTA := "res://assets/provas/%s.png"
const LETRAS_POR_SEGUNDO := 45.0


static func foto(id: String) -> Texture2D:
	return load(PASTA % id) if ResourceLoader.exists(PASTA % id) else null


## Moldura branca, mais larga embaixo, onde vai a legenda.
static func moldura(cor: Color, sombra: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_content_margin_all(8)
	s.content_margin_bottom = 6
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = sombra
	s.shadow_offset = Vector2(sombra, sombra) * 0.5
	return s


## Transforma um botão numa polaroid: foto em cima, nome embaixo.
static func vestir(b: Button, id: String) -> void:
	b.icon = foto(id)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_stylebox_override("normal", moldura(Color(0.96, 0.95, 0.91), 2))
	b.add_theme_stylebox_override("hover", moldura(Color.WHITE, 5))
	b.add_theme_stylebox_override("pressed", moldura(Estilo.POSTIT, 1))
	b.add_theme_stylebox_override("hover_pressed", moldura(Estilo.POSTIT, 3))


## Escreve o texto letra a letra. `Polaroid.completar` mostra o resto de uma vez.
static func revelar(rotulo: Label, texto: String) -> void:
	completar(rotulo)
	rotulo.text = texto
	rotulo.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	rotulo.visible_ratio = 0.0
	var escrita := rotulo.create_tween()
	escrita.tween_property(rotulo, "visible_ratio", 1.0, texto.length() / LETRAS_POR_SEGUNDO)
	rotulo.set_meta("escrita", escrita)
	# Um clique no texto completa (UI-02).
	rotulo.mouse_filter = Control.MOUSE_FILTER_STOP
	if not rotulo.has_meta("clicavel"):
		rotulo.set_meta("clicavel", true)
		rotulo.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed:
				completar(rotulo))


static func completar(rotulo: Label) -> void:
	if rotulo.has_meta("escrita"):
		(rotulo.get_meta("escrita") as Tween).kill()
		rotulo.remove_meta("escrita")
	rotulo.visible_ratio = 1.0
