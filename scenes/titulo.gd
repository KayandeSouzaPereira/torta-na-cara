extends Tela
## A cena do crime ao fundo, o nome em cima e os botões embaixo (ART-12).

const CENA := "res://assets/models/cena_do_crime.glb"
const FONTE := preload("res://assets/fonts/Shrikhand-Regular.ttf")
const VINHO := Color(0.42, 0.06, 0.14)
const MOSTARDA := Color(0.93, 0.68, 0.18)
const ALVO := Vector3(-0.35, 0.55, 0.0)
const DISTANCIA := 9.6
const INCLINACAO := -0.45

var botao_jogar: Button
var botao_configurar: Button
var modo: Label
var nome: Label

var _pivo: Node3D
var _tempo: float = 0.0


func montar() -> void:
	_montar_cena()
	var coluna := coluna_com_margem(20)

	nome = rotulo(coluna, partida.motor.dados()["titulo"])
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.add_theme_font_override("font", FONTE)
	nome.add_theme_font_size_override("font_size", 92)
	nome.add_theme_color_override("font_color", MOSTARDA)
	nome.add_theme_color_override("font_outline_color", VINHO)
	nome.add_theme_constant_override("outline_size", 22)
	nome.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	nome.add_theme_constant_override("shadow_offset_x", 6)
	nome.add_theme_constant_override("shadow_offset_y", 8)

	var vao := Control.new()
	vao.size_flags_vertical = SIZE_EXPAND_FILL
	coluna.add_child(vao)

	var menu := VBoxContainer.new()
	menu.custom_minimum_size.x = 320
	menu.size_flags_horizontal = SIZE_SHRINK_CENTER
	menu.add_theme_constant_override("separation", 8)
	coluna.add_child(menu)
	botao_jogar = botao(menu, "Jogar", func() -> void: ir.emit("jogar"))
	botao_configurar = botao(menu, "Configuração", func() -> void: ir.emit("configuracao"))
	botao(menu, "Sair", func() -> void: get_tree().quit())
	var etiqueta := Folha.new(Folha.Tipo.FICHA)
	menu.add_child(etiqueta)
	modo = rotulo(etiqueta)
	modo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	atualizar()


func atualizar() -> void:
	var config := partida.config
	modo.text = "Modo: sem IA" if config.sem_ia or config.modelo.is_empty() \
		else "Modo: com IA (%s)" % config.modelo


## A câmera balança devagar.
func _process(delta: float) -> void:
	_tempo += delta
	_pivo.rotation.y = sin(_tempo * 0.35) * 0.09


func _montar_cena() -> void:
	var visor := Visor.new()
	add_child(visor)
	var cena: Node = (load(CENA) as PackedScene).instantiate()
	Suspeito3D.vestir(cena)
	visor.tela3d.add_child(cena)
	visor.tela3d.add_child(Particulas.confete())
	Enfeites.salao(visor.tela3d)
	_pivo = Node3D.new()
	_pivo.position = ALVO
	visor.tela3d.add_child(_pivo)
	visor.camera.get_parent().remove_child(visor.camera)
	_pivo.add_child(visor.camera)
	visor.camera.rotation.x = INCLINACAO
	visor.camera.position = Vector3(0, -sin(INCLINACAO), cos(INCLINACAO)) * DISTANCIA
