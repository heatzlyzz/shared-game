shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
#include "common.gdshaderinc"
// View through the window: moon, stars, hills, trees and a sleeping neighbour.

void fragment() {
	vec2 p = vec2(UV.x * 1.6, 1.0 - UV.y);
	vec3 col = mix(vec3(0.075, 0.14, 0.27), vec3(0.012, 0.028, 0.085), smoothstep(0.25, 0.95, p.y));
	vec2 moon = p - vec2(0.72, 0.56) + (1.0 - COLOR.r) * 9.0;
	float d = length(moon);
	col += vec3(0.16, 0.24, 0.40) * exp(-d * 6.0);
	float disc = 1.0 - smoothstep(0.066, 0.069, d);
	float spots = cloud(moon * 2.2 + 0.3);
	col = mix(col, vec3(1.25, 1.3, 1.35) * (0.6 + 0.55 * spots), disc);
	vec2 g = p * 42.0;
	vec2 id = floor(g);
	float pick = hash(id);
	float s = length(fract(g) - 0.5 - (vec2(hash(id + 3.0), hash(id + 9.0)) - 0.5) * 0.7);
	float twinkle = 0.6 + 0.4 * sin(TIME * 1.5 + pick * 60.0);
	col += vec3(0.8, 0.9, 1.0) * step(0.86, pick) * smoothstep(0.09, 0.0, s) * twinkle * (1.0 - disc);
	float wisp = smoothstep(0.5, 0.85, cloud(p * vec2(0.35, 1.1) + TIME * 0.002));
	col = mix(col, vec3(0.10, 0.15, 0.25), wisp * 0.55 * (1.0 - 0.6 * disc));
	float hill = 0.33 + 0.05 * sin(p.x * 5.0 + 1.0) + 0.02 * sin(p.x * 13.0);
	col = mix(col, vec3(0.025, 0.05, 0.085), smoothstep(hill + 0.004, hill - 0.004, p.y));
	float trees = 0.0;
	for (int i = 0; i < 9; i++) {
		float at = (float(i) + 0.3 + 0.5 * hash(vec2(float(i), 2.0))) * 0.19;
		float top = 0.36 + 0.22 * hash(vec2(float(i), 5.0));
		float y = top - p.y;
		float w = 0.16 * y * (0.7 + 0.5 * fract(y * 13.0));
		trees = max(trees, step(0.0, y) * smoothstep(w + 0.003, w - 0.003, abs(p.x - at)));
	}
	col = mix(col, vec3(0.008, 0.018, 0.032), trees);
	ALBEDO = col;
}
