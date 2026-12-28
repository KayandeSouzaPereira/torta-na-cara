extends Node
## Cena de teste do render PS1 (T06). Rode com F6 no editor.

var visor: Visor
var cubo: MeshInstance3D


func _ready() -> void:
	visor = Visor.new()
	add_child(visor)
	cubo = MeshInstance3D.new()
	cubo.mesh = BoxMesh.new()
	var xadrez := Image.create_empty(8, 8, false, Image.FORMAT_RGB8)
	for x in 8:
		for y in 8:
			xadrez.set_pixel(x, y, Color.GOLDENROD if (x + y) % 2 == 0 else Color.WHITE)
	cubo.material_override = Ps1.material(ImageTexture.create_from_image(xadrez))
	visor.tela3d.add_child(cubo)
	visor.camera.position.z = 3.0
	var texto := Label.new()
	texto.text = "Interface em 960x720: ção, ãé. Espaço liga e desliga o tremor."
	add_child(texto)


func _process(delta: float) -> void:
	cubo.rotate_y(delta * 0.5)
	cubo.rotate_x(delta * 0.3)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and event is InputEventKey and event.keycode == KEY_SPACE:
		Ps1.reduzir_tremor(Ps1.intensidade == Ps1.INTENSIDADE_NORMAL)
