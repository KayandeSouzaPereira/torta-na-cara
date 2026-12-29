extends Tela

const FOTO := "res://assets/finais/%s.png"
## O dobro do PNG, sem suavização.
const TAMANHO_DA_FOTO := Vector2(400, 336)
const SEGUNDOS_PARA_REVELAR := 2.0

var resultado: String = ""
var titulo: Label
var botao_de_novo: Button
var foto: TextureRect


func montar() -> void:
	var coluna := folha_na_mesa(Folha.Tipo.FICHA, 900)
	coluna.add_theme_constant_override("separation", 20)
	var final: Dictionary = partida.motor.dados()["acusacao"]["finais"][resultado]
	Estilo.datilografar(rotulo(coluna, "Relatório do inspetor"), 20)
	titulo = Estilo.datilografar(rotulo(coluna, final["titulo"]), 36)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 28)
	coluna.add_child(linha)
	_polaroid(linha)
	var lado := VBoxContainer.new()
	lado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lado.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lado.add_theme_constant_override("separation", 20)
	linha.add_child(lado)
	rotulo(lado, final["texto"])
	var carimbo := Control.new()
	carimbo.custom_minimum_size.y = 90
	carimbo.draw.connect(func() -> void: Estilo.carimbar(
		carimbo, "CASO ENCERRADO", Vector2(carimbo.size.x * 0.7, 50), 30))
	lado.add_child(carimbo)
	botao_de_novo = botao(coluna, "Jogar de novo", func() -> void: ir.emit("jogar"))
	botao(coluna, "Voltar ao título", func() -> void: ir.emit("titulo"))


## A foto do desfecho, um pouco torta sobre a ficha, revelando aos poucos (UI-13).
func _polaroid(pai: Control) -> void:
	var moldura := PanelContainer.new()
	var borda := Polaroid.moldura(Color(0.96, 0.95, 0.91), 4)
	borda.set_content_margin_all(12)
	borda.content_margin_bottom = 44
	moldura.add_theme_stylebox_override("panel", borda)
	foto = TextureRect.new()
	foto.texture = load(FOTO % resultado)
	foto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.custom_minimum_size = TAMANHO_DA_FOTO
	moldura.add_child(foto)

	# Dentro de um Control, o container não desfaz a inclinação.
	var apoio := Control.new()
	apoio.custom_minimum_size = TAMANHO_DA_FOTO + Vector2(24, 56)
	pai.add_child(apoio)
	apoio.add_child(moldura)
	moldura.pivot_offset = apoio.custom_minimum_size / 2.0
	moldura.rotation_degrees = -2.5

	foto.modulate.a = 0.0
	foto.create_tween().tween_property(foto, "modulate:a", 1.0, SEGUNDOS_PARA_REVELAR)
