shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled;

// Traço de desenho animado: escurece o pixel onde a profundidade dá um salto (ART-13).
uniform sampler2D profundidade : hint_depth_texture, filter_nearest;
uniform vec4 tinta : source_color = vec4(0.09, 0.04, 0.07, 1.0);
// Salto mínimo, em fração da distância até a câmera.
uniform float limite = 0.012;

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.0, 1.0);
}

float distancia(vec2 uv, mat4 inversa) {
	float d = texture(profundidade, uv).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 vista = inversa * vec4(ndc, 1.0);
	return -vista.z / vista.w;
}

void fragment() {
	vec2 p = 1.0 / VIEWPORT_SIZE;
	float c = distancia(SCREEN_UV, INV_PROJECTION_MATRIX);
	// Segunda diferença: um chão inclinado não conta, só degraus e quinas.
	float x = distancia(SCREEN_UV + vec2(p.x, 0.0), INV_PROJECTION_MATRIX)
		+ distancia(SCREEN_UV - vec2(p.x, 0.0), INV_PROJECTION_MATRIX) - 2.0 * c;
	float y = distancia(SCREEN_UV + vec2(0.0, p.y), INV_PROJECTION_MATRIX)
		+ distancia(SCREEN_UV - vec2(0.0, p.y), INV_PROJECTION_MATRIX) - 2.0 * c;
	// Só o lado mais próximo é pintado, para o traço ter um pixel.
	if (max(x, y) < c * limite) {
		discard;
	}
	ALBEDO = tinta.rgb;
}
