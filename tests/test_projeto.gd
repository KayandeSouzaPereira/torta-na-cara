extends TesteBase


func test_caso_e_json_valido() -> void:
	var texto := FileAccess.get_file_as_string("res://data/cases/torta_na_cara.json")
	verificar(JSON.parse_string(texto) is Dictionary, "caso não é um JSON válido")


func test_janela_4_por_3() -> void:
	igual(ProjectSettings.get_setting("display/window/size/viewport_width"), 960, "largura")
	igual(ProjectSettings.get_setting("display/window/size/viewport_height"), 720, "altura")
