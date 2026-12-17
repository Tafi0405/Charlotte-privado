shader_type canvas_item;
// Empapelado: reemplaza solo el celeste liso de la pared y respeta las líneas negras.

uniform vec3 color_a : source_color = vec3(0.75, 0.9, 1.0);
uniform vec3 color_b : source_color = vec3(1.0);
uniform int dibujo : hint_range(0, 2) = 0; // 0 lunares, 1 rayas, 2 rombos
uniform float tamanio = 90.0;

varying vec2 lugar;

void vertex() { lugar = VERTEX; }

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	float celeste = smoothstep(0.0, 0.06, original.b - original.r);
	float fuerza = 0.0;
	vec2 p = lugar / tamanio;
	if (dibujo == 0) {
		p.x += 0.5 * mod(floor(p.y), 2.0);
		fuerza = 1.0 - smoothstep(0.13, 0.16, length(fract(p) - 0.5));
	} else if (dibujo == 1) {
		fuerza = smoothstep(0.48, 0.52, abs(fract(p.x) - 0.5) * 2.0);
	} else {
		vec2 q = abs(fract(p) - 0.5);
		fuerza = 1.0 - smoothstep(0.02, 0.05, abs(q.x + q.y - 0.42));
	}
	vec3 papel = mix(color_a, color_b, fuerza);
	papel *= mix(1.06, 0.84, UV.y);
	COLOR = vec4(mix(original.rgb, papel * clamp(original.b * 1.3, 0.0, 1.0), celeste), original.a);
}
