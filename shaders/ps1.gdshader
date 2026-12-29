shader_type spatial;
render_mode specular_disabled;

// Textura sem suavização. uv_escala e uv_deslocamento escolhem o quadro do atlas.
uniform sampler2D albedo : source_color, filter_nearest, hint_default_white;
uniform vec2 uv_escala = vec2(1.0);
uniform vec2 uv_deslocamento = vec2(0.0);
// 0 desliga o tremor, 1 arredonda os vértices para a grade de 480x360 (ART-04).
uniform float intensidade : hint_range(0.0, 1.0) = 1.0;
// 1 faz a superfície brilhar sozinha: lâmpada e luar.
uniform float brilho = 0.0;

void vertex() {
	vec4 recorte = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	vec3 ndc = recorte.xyz / recorte.w;
	vec2 grade = vec2(240.0, 180.0);
	ndc.xy = mix(ndc.xy, floor(ndc.xy * grade + 0.5) / grade, intensidade);
	POSITION = vec4(ndc * recorte.w, recorte.w);
}

void fragment() {
	ALBEDO = texture(albedo, UV * uv_escala + uv_deslocamento).rgb;
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * brilho;
}

// Cel shading: a luz cai em três faixas, sem degradê (ART-13).
void light() {
	float n = dot(NORMAL, LIGHT);
	float faixa = n > 0.55 ? 1.0 : (n > 0.05 ? 0.55 : 0.0);
	DIFFUSE_LIGHT += faixa * ATTENUATION * LIGHT_COLOR / PI;
}
