shader_type spatial;
#include "common.gdshaderinc"
// Glazed tiles laid on world position. Works on floors and walls.
uniform vec3 color_a : source_color = vec3(0.85, 0.80, 0.70);
uniform vec3 color_b : source_color = vec3(0.30, 0.42, 0.42);
uniform vec3 grout : source_color = vec3(0.55, 0.52, 0.47);
uniform vec2 tile = vec2(0.3, 0.3);
uniform float checker = 1.0; // 1 = chessboard, 0 = colour A with a little variation
uniform float brick_offset = 0.0; // 0.5 staggers every other row
uniform float roughness = 0.22;
varying vec3 world;
varying vec3 world_n;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 an = abs(world_n);
	vec2 p = an.y > 0.6 ? world.xz : (an.x > 0.6 ? world.zy : world.xy);
	vec2 q = p / tile;
	q.x += mod(floor(q.y), 2.0) * brick_offset;
	vec2 id = floor(q);
	vec2 f = fract(q) * tile;
	vec2 e = min(f, tile - f);
	float d = min(e.x, e.y);
	float aa = max(fwidth(p.x), fwidth(p.y));
	float face = smoothstep(0.0015, 0.004 + aa, d);
	float pick = hash(id);
	float cloudy = cloud(p * 0.6 + pick * 3.0);
	vec3 col = mix(color_a, color_b, mod(id.x + id.y, 2.0) * checker);
	col *= 0.86 + 0.16 * pick + 0.22 * (cloudy - 0.4);
	ALBEDO = mix(grout, col, face);
	ROUGHNESS = mix(0.9, roughness + 0.2 * cloudy, face);
	float rounded = smoothstep(0.0, 0.012, d);
	NORMAL = bump(NORMAL, VERTEX, (rounded * 0.0016 + cloudy * 0.0006) * near_fade(VERTEX, 7.0));
}
