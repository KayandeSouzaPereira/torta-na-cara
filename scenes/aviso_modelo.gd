class_name AvisoModelo
extends PanelContainer
## Etiqueta no canto, por cima de qualquer tela, enquanto o modelo local carrega (IA-17).

## Carga mais rápida que isto nem aparece.
const ESPERA_PARA_MOSTRAR := 1.0
const TEMPO_DO_RESULTADO := 4.0

var partida: Tela.PartidaJogo
var texto: Label

var _provedor: ProvedorIA
var _carregando_ha: float = 0.0
var _resultado_por: float = 0.0


func _init(p_partida: Tela.PartidaJogo) -> void:
	partida = p_partida
	visible = false
	mouse_filter = MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", Estilo.cartao(Estilo.POSTIT, Estilo.VERMELHO, 3))
	texto = Label.new()
	texto.add_theme_font_size_override("font_size", 20)
	add_child(texto)
	set_anchors_preset(PRESET_BOTTOM_RIGHT)
	grow_horizontal = GROW_DIRECTION_BEGIN
	grow_vertical = GROW_DIRECTION_BEGIN
	offset_right = -6
	offset_bottom = -2


func _process(delta: float) -> void:
	var provedor: ProvedorIA = partida.servico.provedor
	if provedor.aquecendo:
		if provedor != _provedor:
			_provedor = provedor
			_carregando_ha = 0.0
		_carregando_ha += delta
		_resultado_por = 0.0
		visible = _carregando_ha >= ESPERA_PARA_MOSTRAR
		texto.text = "Carregando o modelo... %d s" % int(_carregando_ha)
		return
	if _provedor != null:  # acabou de terminar
		if visible:
			_resultado_por = TEMPO_DO_RESULTADO
			texto.text = "Modelo pronto!" if _provedor.carregou \
				else "Não deu para carregar o modelo."
		_provedor = null
	if _resultado_por > 0.0:
		_resultado_por -= delta
		visible = _resultado_por > 0.0
	else:
		visible = false
