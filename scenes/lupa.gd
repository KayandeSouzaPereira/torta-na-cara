class_name Lupa
extends Control
## A pista de perto: polaroid grande por cima da tela (UI-11).

var vista: Visualizador
var texto: Label
var nome: Label


func _init() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	visible = false
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.7)
	fundo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	fundo.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			hide())
	add_child(fundo)
	var meio := CenterContainer.new()
	meio.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	meio.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(meio)
	var moldura := PanelContainer.new()
	moldura.add_theme_stylebox_override("panel", Polaroid.moldura(Color.WHITE, 8))
	meio.add_child(moldura)
	var coluna := VBoxContainer.new()
	coluna.custom_minimum_size.x = 420
	coluna.add_theme_constant_override("separation", 8)
	moldura.add_child(coluna)
	vista = Visualizador.new(384, 3)
	vista.size_flags_horizontal = SIZE_SHRINK_CENTER
	coluna.add_child(vista)
	nome = Tela.rotulo(coluna)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Estilo.datilografar(nome, 24)
	texto = Tela.rotulo(coluna)
	texto.add_theme_font_size_override("font_size", 20)
	Tela.botao(coluna, "Fechar", hide)


func abrir(prova: Dictionary) -> void:
	vista.mostrar(prova["id"])
	nome.text = prova["nome"]
	Polaroid.revelar(texto, prova["descricao"])
	show()
