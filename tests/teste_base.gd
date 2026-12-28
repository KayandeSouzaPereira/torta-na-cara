class_name TesteBase
extends RefCounted
## Base dos testes. Cada método "test_*" é um teste.

var arvore: SceneTree
var falhas: PackedStringArray = []
var verificacoes: int = 0


func verificar(condicao: bool, mensagem: String) -> void:
	verificacoes += 1
	if not condicao:
		falhas.append(mensagem)


func igual(obtido: Variant, esperado: Variant, mensagem: String) -> void:
	verificar(
		typeof(obtido) == typeof(esperado) and obtido == esperado,
		"%s: esperado %s, obtido %s" % [mensagem, str(esperado), str(obtido)])
