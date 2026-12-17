shader_type canvas_item;
// Temblor de línea a mano y deformación para el final de la intro.

uniform float temblor = 0.0022;
uniform float locura : hint_range(0.0, 1.0) = 0.0;

float azar(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(azar(i), azar(i + vec2(1, 0)), f.x), mix(azar(i + vec2(0, 1)), azar(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	// Cambia 7 veces por segundo, como dibujos repetidos
	float cuadro = floor(TIME * 7.0);
	vec2 uv = UV;
	uv += (vec2(ruido(UV * 26.0 + cuadro * 17.0), ruido(UV * 26.0 - cuadro * 13.0)) - 0.5) * temblor * 2.0;

	float l = locura * locura;
	uv.x += sin(UV.y * 14.0 + TIME * 5.0) * 0.06 * l;
	uv.y += cos(UV.x * 11.0 - TIME * 4.0) * 0.05 * l;
	uv = mix(uv, vec2(0.5) + (uv - 0.5) * (1.0 + 0.25 * sin(TIME * 3.0)), l);

	vec3 color = texture(TEXTURE, uv).rgb;
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) { color = vec3(0.0); }

	// Manchas negras que se comen el dibujo
	float mancha = ruido(UV * 5.0 + TIME * 0.4) * 0.7 + ruido(UV * 13.0 - TIME * 0.6) * 0.3;
	color *= smoothstep(locura * 1.25 - 0.25, locura * 1.25 - 0.15, mancha);
	COLOR = vec4(color, COLOR.a);
}
