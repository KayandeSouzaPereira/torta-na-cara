extends TesteBase


func test_visor_desenha_em_480x360() -> void:  # ART-01, ART-02
	igual(ProjectSettings.get_setting("rendering/renderer/rendering_method"),
		"gl_compatibility", "renderizador")
	var visor := Visor.new()
	arvore.root.add_child(visor)
	await arvore.process_frame
	igual(visor.tela3d.size, Vector2i(480, 360), "resolução do 3D")
	igual(visor.size, Vector2(960, 720), "tamanho na janela")
	igual(visor.texture_filter, CanvasItem.TEXTURE_FILTER_NEAREST, "filtro")
	igual(visor.tela3d.msaa_3d, Viewport.MSAA_DISABLED, "anti-aliasing")
	visor.free()


func test_tremor_ajustavel() -> void:  # ART-04, ART-05
	var material := Ps1.material(null)
	igual(material.get_shader_parameter("intensidade"), 1.0, "normal")
	Ps1.reduzir_tremor(true)
	igual(material.get_shader_parameter("intensidade"), Ps1.INTENSIDADE_REDUZIDA, "reduzido")
	Ps1.reduzir_tremor(false)


func test_opcao_de_tremor_e_salva() -> void:  # ART-05
	var config := Config.new("user://teste_tremor.cfg")
	config.reduzir_tremor = true
	config.salvar()
	var lida := Config.new("user://teste_tremor.cfg")
	lida.carregar()
	verificar(lida.reduzir_tremor, "não salvou")
	DirAccess.remove_absolute("user://teste_tremor.cfg")
