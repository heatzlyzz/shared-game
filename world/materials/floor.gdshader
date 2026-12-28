shader_type spatial;
#include "common.gdshaderinc"
// Oak floorboards running along X, with staggered ends.
uniform vec3 color_a : source_color = vec3(0.46, 0.27, 0.14);
uniform vec3 color_b : source_color = vec3(0.64, 0.41, 0.23);
uniform float board_width = 0.15;
uniform float board_length = 1.7;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float row = floor(world.z / board_width);
	float along = world.x / board_length + hash(vec2(row, 3.0));
	vec2 id = vec2(floor(along), row);
	float pick = hash(id);
	vec2 edge = vec2(fract(along) * board_length, fract(world.z / board_width) * board_width);
	edge = min(edge, vec2(board_length, board_width) - edge);
	float d = min(edge.x, edge.y);
	float px = max(fwidth(world.x), fwidth(world.z));
	float gap = 1.0 - smoothstep(0.0012, 0.0035 + px, d);
	gap *= clamp(0.008 / px, 0.0, 1.0);

	vec2 uv = world.xz + pick * vec2(17.0, 5.0);
	float warp = cloud(uv * vec2(0.18, 0.8));
	float rings = 0.5 + 0.5 * sin((uv.y * 12.0 + warp * 10.0) * 6.2832);
	float fibre = cloud(uv * vec2(0.45, 8.0));
	vec3 col = mix(color_a, color_b, pick) * (0.75 + 0.22 * rings * fibre + 0.42 * (fibre - 0.4));
	ALBEDO = col * (1.0 - 0.8 * gap);
	ROUGHNESS = 0.3 + 0.28 * (1.0 - fibre) + 0.12 * pick + 0.3 * gap;
	SPECULAR = 0.5;
	float height = fibre * 0.0008 + smoothstep(0.0, 0.006, d) * 0.0018;
	NORMAL = bump(NORMAL, VERTEX, height * near_fade(VERTEX, 7.0));
}
