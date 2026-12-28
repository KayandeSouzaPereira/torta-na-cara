class_name Particulas
extends RefCounted
## Poeira no foco, fumaça do café, suor, respingo e confete (ART-18).


static func _nova(quantidade: int, vida: float, tamanho: float, cor: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = quantidade
	p.lifetime = vida
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	var quadro := QuadMesh.new()
	quadro.size = Vector2(tamanho, tamanho)
	quadro.material = material
	p.mesh = quadro
	p.color = cor
	p.spread = 180.0
	return p


## Some aos poucos no fim da vida.
static func _desvanecer(p: CPUParticles3D) -> void:
	var rampa := Gradient.new()
	rampa.offsets = PackedFloat32Array([0.0, 0.2, 0.7, 1.0])
	rampa.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = rampa


static func poeira() -> CPUParticles3D:
	var p := _nova(70, 9.0, 0.035, Color(1.0, 0.9, 0.65, 0.55))
	p.position = Vector3(-0.4, 3.0, 0.4)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(1.8, 1.6, 1.0)
	p.gravity = Vector3(0.0, -0.015, 0.0)
	p.initial_velocity_min = 0.02
	p.initial_velocity_max = 0.09
	p.preprocess = 9.0
	_desvanecer(p)
	return p


static func fumaca() -> CPUParticles3D:
	var p := _nova(16, 2.8, 0.11, Color(0.85, 0.85, 0.92, 0.4))
	p.position = Vector3(1.2, 1.52, 1.4)  # a xícara sobre a mesa
	p.direction = Vector3.UP
	p.spread = 14.0
	p.gravity = Vector3(0.05, 0.08, 0.0)
	p.initial_velocity_min = 0.15
	p.initial_velocity_max = 0.3
	p.preprocess = 3.0
	_desvanecer(p)
	return p


## Gotas que espirram da testa de quem está tenso.
static func suor() -> CPUParticles3D:
	var p := _nova(5, 0.8, 0.09, Color(0.55, 0.78, 1.0))
	p.position = Vector3(0.0, 2.75, 0.55)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.4, 0.1, 0.05)
	p.direction = Vector3.UP
	p.spread = 65.0
	p.gravity = Vector3(0.0, -5.0, 0.0)
	p.initial_velocity_min = 0.9
	p.initial_velocity_max = 1.6
	p.emitting = false
	return p


## Chantilly voando quando uma mentira cai.
static func respingo() -> CPUParticles3D:
	var p := _nova(45, 1.1, 0.13, Color(1.0, 0.98, 0.92))
	p.position = Vector3(0.0, 2.4, 0.8)
	p.direction = Vector3(0.0, 1.0, 0.6)
	p.spread = 75.0
	p.gravity = Vector3(0.0, -8.0, 0.0)
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	p.one_shot = true
	p.explosiveness = 0.95
	p.emitting = false
	return p


## O confete da festa que não acabou bem.
static func confete() -> CPUParticles3D:
	var p := _nova(90, 9.0, 0.09, Color.WHITE)
	p.position = Vector3(0.0, 4.5, 0.0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(5.0, 0.2, 3.0)
	p.direction = Vector3.DOWN
	p.spread = 30.0
	p.gravity = Vector3(0.0, -0.12, 0.0)
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.6
	p.preprocess = 9.0
	var cores := Gradient.new()
	cores.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	cores.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75])
	cores.colors = PackedColorArray([Estilo.VERMELHO, Estilo.POSTIT,
		Color(0.45, 0.75, 0.4), Color(0.55, 0.7, 1.0)])
	p.color_initial_ramp = cores
	return p
