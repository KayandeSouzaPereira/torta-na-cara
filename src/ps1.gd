class_name Ps1
extends RefCounted
## Materiais com o shader PS1 e a intensidade do tremor (ART-04, ART-05).

const SHADER := preload("res://shaders/ps1.gdshader")
const INTENSIDADE_NORMAL := 1.0
const INTENSIDADE_REDUZIDA := 0.25

static var intensidade: float = INTENSIDADE_NORMAL
static var _materiais: Array[WeakRef] = []


static func material(textura: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	if textura != null:
		m.set_shader_parameter("albedo", textura)
	m.set_shader_parameter("intensidade", intensidade)
	_materiais.append(weakref(m))
	return m


static func reduzir_tremor(reduzir: bool) -> void:
	intensidade = INTENSIDADE_REDUZIDA if reduzir else INTENSIDADE_NORMAL
	var vivos: Array[WeakRef] = []
	for ref in _materiais:
		var m: ShaderMaterial = ref.get_ref()
		if m != null:
			m.set_shader_parameter("intensidade", intensidade)
			vivos.append(ref)
	_materiais = vivos
