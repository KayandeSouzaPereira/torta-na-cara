extends SceneTree
## Roda todo tests/test_*.gd. Sai com código 1 se algo falhar.


## Erro de script não derruba o processo, então é capturado para virar falha.
class CapturaErros extends Logger:
	var erros: PackedStringArray = []

	func _log_error(_funcao: String, arquivo: String, linha: int, codigo: String,
			motivo: String, _editor: bool, tipo: int,
			_pilhas: Array[ScriptBacktrace]) -> void:
		if tipo != ERROR_TYPE_WARNING:
			erros.append("%s:%d %s %s" % [arquivo, linha, codigo, motivo])


var _captura := CapturaErros.new()


func _initialize() -> void:
	OS.add_logger(_captura)
	_rodar.call_deferred()


func _rodar() -> void:
	var total := 0
	var falhas: PackedStringArray = []
	var arquivos := Array(DirAccess.get_files_at("res://tests"))
	arquivos.sort()
	for arquivo: String in arquivos:
		if not (arquivo.begins_with("test_") and arquivo.ends_with(".gd")):
			continue
		var script := load("res://tests/" + arquivo) as GDScript
		if script == null or not script.can_instantiate():
			falhas.append("%s: não compila" % arquivo)
			continue
		for metodo: Dictionary in script.get_script_method_list():
			var nome: String = metodo["name"]
			if not nome.begins_with("test_"):
				continue
			var teste: TesteBase = script.new()
			teste.arvore = self
			var erros_antes := _captura.erros.size()
			await teste.call(nome)
			total += 1
			for i in range(erros_antes, _captura.erros.size()):
				teste.falhas.append("erro de execução: " + _captura.erros[i])
			if teste.verificacoes == 0:
				teste.falhas.append("não verificou nada")
			for falha in teste.falhas:
				falhas.append("%s %s: %s" % [arquivo, nome, falha])
	for falha in falhas:
		print("FALHOU ", falha)
	if total == 0:
		print("FALHOU nenhum teste encontrado")
	print("%d testes, %d falhas" % [total, falhas.size()])
	OS.remove_logger(_captura)
	quit(1 if total == 0 or not falhas.is_empty() else 0)
