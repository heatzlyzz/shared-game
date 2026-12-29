shader_type spatial;
#include "common.gdshaderinc"
// Deep green wallpaper with a repeating leaf-and-flower motif.
uniform vec3 base_color : source_color = vec3(0.17, 0.33, 0.32);
uniform vec3 motif_color : source_color = vec3(0.29, 0.47, 0.42);
uniform vec3 gold_color : source_color = vec3(0.72, 0.56, 0.30);
uniform int pattern = 0; // 0 flowers, 1 stripes, 2 stars, 3 diamonds, 4 waves, 5 snowflakes
varying vec3 world;
varying vec3 world_n;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

float petals(vec2 p, float count, float inner, float outer) {
	float a = atan(p.x, p.y);
	return length(p) - mix(inner, outer, pow(abs(cos(a * count * 0.5)), 0.8));
}

float leaf(vec2 p, vec2 at, float angle, vec2 size) {
	p -= at;
	p = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle))) * p;
	float w = size.x * (1.0 - pow(abs(p.y) / size.y, 2.0));
	return max(abs(p.x) - w, abs(p.y) - size.y) * 0.7;
}

void fragment() {
	vec2 p = abs(world_n.x) > 0.5 ? world.zy : world.xy;
	float aa = fwidth(p.y) + fwidth(p.x) + 0.0004; // before the rows are shifted, or seams show
	vec2 world_p = p;
	vec2 cell = vec2(0.34, 0.44);
	float column = floor(p.x / cell.x);
	p.y += mod(column, 2.0) * cell.y * 0.5;
	vec2 q = (fract(p / cell) - 0.5) * cell;
	vec2 m = vec2(abs(q.x), q.y);
	float flower = petals(q - vec2(0.0, 0.07), 6.0, 0.022, 0.052);
	float leaves = leaf(m, vec2(0.05, -0.035), -0.75, vec2(0.02, 0.055));
	leaves = min(leaves, leaf(m, vec2(0.036, -0.105), -0.6, vec2(0.014, 0.042)));
	leaves = min(leaves, leaf(m, vec2(0.1, 0.1), 0.5, vec2(0.012, 0.04)));
	float stem = max(abs(q.x) - 0.0022, abs(q.y + 0.07) - 0.09);
	float heart = length(q - vec2(0.0, 0.07)) - 0.013;
	float outline = abs(flower - 0.007) - 0.0016;
	float vine = abs(m.x - (0.125 + 0.028 * sin(p.y / cell.y * 6.2832))) - 0.0022;
	
	float motif = 1.0 - smoothstep(-aa, aa, min(flower, min(leaves, stem)));
	float gold = 1.0 - smoothstep(-aa, aa, min(heart, min(outline, vine)));
	gold *= clamp(0.006 / aa, 0.0, 1.0);
	if (pattern == 1) {
		float s = abs(fract(p.x / 0.16) - 0.5) * 0.16;
		motif = 1.0 - smoothstep(-aa, aa, s - 0.04);
		gold = (1.0 - smoothstep(-aa, aa, abs(s - 0.048) - 0.0015)) * clamp(0.006 / aa, 0.0, 1.0);
	} else if (pattern == 2) {
		motif = 1.0 - smoothstep(-aa, aa, petals(q - vec2(0.09, -0.12), 4.0, 0.004, 0.022));
		gold = 1.0 - smoothstep(-aa, aa, petals(q - vec2(-0.04, 0.05), 5.0, 0.014, 0.034));
	} else if (pattern == 3) {
		vec2 d = abs(q) / cell; // diamonds that touch, with a small one inside
		float edge = (d.x + d.y - 0.5) * 0.27;
		motif = 1.0 - smoothstep(-aa, aa, edge + 0.045);
		gold = (1.0 - smoothstep(-aa, aa, abs(edge + 0.012) - 0.0018)) * clamp(0.006 / aa, 0.0, 1.0);
		gold = max(gold, 1.0 - smoothstep(-aa, aa, petals(q, 4.0, 0.008, 0.026)));
	} else if (pattern == 4) {
		vec2 w = world_p; // rows of scallops like a calm sea
		float row = floor(w.y / 0.11);
		vec2 s = vec2(fract(w.x / 0.24 + mod(row, 2.0) * 0.5) - 0.5, fract(w.y / 0.11)) * vec2(0.24, 0.11);
		float arc = length(s) - 0.105;
		motif = 1.0 - smoothstep(-aa, aa, length(s) - 0.072);
		gold = (1.0 - smoothstep(-aa, aa, abs(arc) - 0.003)) * clamp(0.008 / aa, 0.0, 1.0);
	} else if (pattern == 5) {
		vec2 s = q - vec2(0.03, 0.05);
		float a = abs(mod(atan(s.y, s.x) + 0.5236, 1.0472) - 0.5236);
		vec2 arm = length(s) * vec2(cos(a), sin(a));
		float flake = max(arm.y - 0.0035, arm.x - 0.062);
		flake = min(flake, max(abs(arm.y - (arm.x - 0.034) * 1.0) - 0.0035, max(arm.x - 0.052, 0.034 - arm.x)));
		gold = 1.0 - smoothstep(-aa, aa, flake);
		motif = 1.0 - smoothstep(-aa, aa, min(length(q + vec2(0.1, 0.13)) - 0.014, length(q - vec2(0.13, -0.08)) - 0.008));
	}
	float paper = cloud(p * 0.7);
	vec3 col = mix(base_color, motif_color, motif * 0.85);
	col = mix(col, gold_color, gold * 0.6);
	ALBEDO = col * (0.9 + 0.2 * paper);
	float seam = abs(fract(world_p.x / 1.06) - 0.5) * 1.06; // where two rolls of paper meet
	ALBEDO *= 1.0 - 0.16 * (1.0 - smoothstep(0.0006, 0.0022 + aa, 0.53 - seam)) * clamp(0.006 / aa, 0.0, 1.0);
	ROUGHNESS = mix(0.85, 0.5, gold);
	NORMAL = bump(NORMAL, VERTEX, (motif * 0.0009 + cloud(p * 6.0) * 0.00015) * near_fade(VERTEX, 5.0));
}
