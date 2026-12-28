class_name Orbita
extends Node3D
## A câmera gira em volta do suspeito (ART-11). O enquadramento usa h_offset e
## v_offset, então o suspeito continua no mesmo ponto da tela em qualquer ângulo.

const ALTURA_DO_ALVO := 2.45
const DISTANCIA := 10.2
const INCLINACAO := -0.2
const INCLINACAO_MINIMA := -0.55
const INCLINACAO_MAXIMA := 0.0
## Radianos por pixel arrastado.
const PASSO := Vector2(0.01, 0.004)


func _init(camera: Camera3D) -> void:
	position.y = ALTURA_DO_ALVO
	camera.get_parent().remove_child(camera)
	add_child(camera)
	camera.position = Vector3(0, 0, DISTANCIA)
	camera.h_offset = 1.9
	camera.v_offset = -1.05
	reiniciar()


func girar(arrasto: Vector2) -> void:
	rotation.y = wrapf(rotation.y - arrasto.x * PASSO.x, -PI, PI)
	rotation.x = clampf(rotation.x - arrasto.y * PASSO.y, INCLINACAO_MINIMA, INCLINACAO_MAXIMA)


func reiniciar() -> void:
	rotation = Vector3(INCLINACAO, 0, 0)
