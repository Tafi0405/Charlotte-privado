shader_type canvas_item;
// Oscurece los bordes cuando baja la cordura y los tiñe de rosa con la toxicidad.

uniform float locura : hint_range(0.0, 1.0) = 0.0;
uniform float toxicidad : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float pulso = 0.9 + 0.1 * sin(TIME * mix(1.5, 5.0, max(locura, toxicidad)));
	float borde = smoothstep(mix(0.5, 0.2, max(locura, toxicidad)), 0.8, distance(UV, vec2(0.5)));
	vec3 tono = mix(vec3(0.08, 0.0, 0.1), vec3(0.85, 0.1, 0.65), toxicidad / max(locura + toxicidad, 0.001));
	COLOR = vec4(tono, borde * pulso * clamp(max(locura, toxicidad * 1.3), 0.0, 1.0));
}
