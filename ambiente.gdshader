shader_type canvas_item;
// Sombra que se cierra desde los bordes: cuanto más alta, más encierro.

uniform float encierro : hint_range(0.0, 1.0) = 0.3;
uniform vec3 tono : source_color = vec3(0.05, 0.02, 0.09);

void fragment() {
	float respiracion = 1.0 + 0.06 * encierro * sin(TIME * 1.6);
	float borde = smoothstep(mix(0.75, 0.16, encierro), mix(1.1, 0.62, encierro), distance(UV, vec2(0.5)) * respiracion);
	COLOR = vec4(tono, max(borde * 0.95, encierro * 0.3));
}
