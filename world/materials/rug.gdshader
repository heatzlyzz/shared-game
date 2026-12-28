shader_type spatial;
#include "common.gdshaderinc"
// Persian-style rug. UV is in metres from the centre.
instance uniform vec2 rug_size = vec2(3.4, 2.8);
instance uniform float medallion = 1.0;
instance uniform vec3 field : source_color = vec3(0.47, 0.13, 0.12);
instance uniform vec3 navy : source_color = vec3(0.12, 0.17, 0.27);
uniform vec3 sand : source_color = vec3(0.82, 0.69, 0.49);
instance uniform vec3 rust : source_color = vec3(0.72, 0.36, 0.20);

float diamond(vec2 p, vec2 r) {
	return abs(p.x) / r.x + abs(p.y) / r.y - 1.0;
}

float inside(float d, float aa) {
	return 1.0 - smoothstep(-aa, aa, d);
}

float star(vec2 p, float r) {
	p = abs(p);
	return min(max(p.x, p.y) - r * 0.72, (p.x + p.y) * 0.7071 - r * 0.72);
}

void fragment() {
	vec2 p = UV;
	p = floor(p * 150.0) / 150.0 * 0.6 + p * 0.4; // slightly stepped, like knots
	vec2 q = abs(p);
	vec2 to_edge = rug_size * 0.5 - q;
	float e = min(to_edge.x, to_edge.y);
	float along = to_edge.x < to_edge.y ? p.y : p.x;
	float aa = fwidth(UV.x) + fwidth(UV.y) + 0.0015;
	// field with small repeating flowers
	vec3 col = field;
	vec2 g = vec2(0.24, 0.24);
	vec2 cid = floor(p / g);
	vec2 c = p - (cid + 0.5) * g;
	float odd = mod(cid.x + cid.y, 2.0);
	col = mix(col, mix(rust, sand, odd), inside(star(c, 0.045), aa));
	col = mix(col, navy, inside(star(c, 0.018), aa));
	col = mix(col, rust, inside(abs(abs(c.x) + abs(c.y) - 0.115) - 0.004, aa) * 0.7);
	// central medallion
	if (medallion > 0.5) {
	float m = diamond(p, vec2(1.0, 0.8)) * 0.6;
	float scallop = 0.03 * abs(sin(atan(p.y, p.x) * 12.0));
	col = mix(col, sand, inside(m - 0.03 - scallop, aa));
	col = mix(col, navy, inside(m - scallop, aa));
	float ring = diamond(p, vec2(0.72, 0.56)) * 0.45;
	col = mix(col, rust, inside(abs(ring) - 0.012, aa));
	col = mix(col, field, inside(diamond(p, vec2(0.52, 0.4)) * 0.3, aa));
	col = mix(col, sand, inside(star(p, 0.17), aa));
	col = mix(col, navy, inside(star(p, 0.12), aa));
	col = mix(col, rust, inside(star(p, 0.06), aa));
	// corners
	float corner = diamond(rug_size * 0.5 - q - 0.3, vec2(0.62, 0.5)) * 0.4;
	col = mix(col, sand, inside(corner - 0.025, aa));
	col = mix(col, navy, inside(corner, aa));
	col = mix(col, rust, inside(abs(corner + 0.09) - 0.012, aa));
	}
	// borders
	if (e < 0.3) {
		col = navy;
		float cell = 0.2;
		vec2 b = vec2((fract(along / cell) - 0.5) * cell, e - 0.165);
		col = mix(col, rust, inside(diamond(b, vec2(0.09, 0.075)) * 0.06, aa));
		col = mix(col, sand, inside(star(b, 0.036), aa));
		col = mix(col, field, inside(star(b, 0.016), aa));
	}
	col = mix(col, sand, inside(abs(e - 0.29) - 0.012, aa));
	col = mix(col, rust, inside(abs(e - 0.262) - 0.007, aa));
	col = mix(col, sand, inside(abs(e - 0.06) - 0.01, aa));
	col = mix(col, field, inside(e - 0.045, aa));
	float pile = cloud(UV * 5.0);
	float wear = cloud(UV * 0.35);
	ALBEDO = col * (0.55 + 0.45 * pile + 0.4 * wear);
	ROUGHNESS = 1.0;
	SPECULAR = 0.1;
	NORMAL = bump(NORMAL, VERTEX, pile * 0.006 * near_fade(VERTEX, 6.0));
}
