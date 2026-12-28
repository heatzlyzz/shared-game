shader_type spatial;
#include "common.gdshaderinc"
// Old hand-made bricks. COLOR darkens them (used for soot inside the fireplace).
uniform vec3 color_a : source_color = vec3(0.45, 0.20, 0.14);
uniform vec3 color_b : source_color = vec3(0.68, 0.36, 0.24);
uniform vec3 mortar : source_color = vec3(0.56, 0.50, 0.44);
varying vec3 world;
varying vec3 world_n;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 an = abs(world_n);
	vec2 p = an.y > 0.6 ? world.xz : (an.x > 0.6 ? world.zy : world.xy);
	vec2 size = vec2(0.215, 0.075);
	float row = floor(p.y / size.y);
	float x = p.x / size.x + mod(row, 2.0) * 0.5;
	vec2 id = vec2(floor(x), row);
	vec2 f = vec2(fract(x), fract(p.y / size.y)) * size;
	f += (vec2(cloud(p * 1.7), cloud(p * 1.7 + 0.5)) - 0.5) * 0.008;
	vec2 e = min(f, size - f);
	float d = min(e.x, e.y);
	float face = smoothstep(0.003, 0.010, d);
	float grit = cloud(p * 2.6);
	float pick = hash(id);
	vec3 col = mix(color_a, color_b, pick) * (0.65 + 0.7 * grit);
	col = mix(col, mortar * 0.5, step(0.88, hash(id + 7.0)) * 0.45);
	col = mix(mortar * (0.55 + 0.6 * grit), col, face);
	ALBEDO = col * to_linear(COLOR.rgb);
	ROUGHNESS = 0.9;
	AO = mix(0.6, 1.0, face);
	NORMAL = bump(NORMAL, VERTEX, (face * 0.006 + grit * 0.004) * near_fade(VERTEX, 9.0));
}
