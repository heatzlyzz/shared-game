shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
#include "common.gdshaderinc"
// Stylised fire: scrolling noise cut into tongues, hot in the middle.

// 1 burns purple, see gameplay/purple_fire.gd
instance uniform float violet : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	float seed = COLOR.r * 7.0;
	float t = TIME * (0.55 + COLOR.r * 0.15);
	float sway = (cloud(vec2(uv.y * 0.35 + seed, t * 0.35)) - 0.5) * 0.45 * uv.y;
	float x = (uv.x - 0.5) * 2.0 + sway;
	float n = cloud(vec2(x * 0.33 + seed, uv.y * 0.3 - t * 0.75));
	float n2 = cloud(vec2(x * 0.85 - seed, uv.y * 0.55 - t * 1.25));
	float body = 1.0 - pow(abs(x), 2.2) - uv.y * 1.15;
	float f = body + (n - 0.5) * 1.5 * (0.35 + uv.y) + (n2 - 0.5) * 0.7 * uv.y;
	f *= smoothstep(0.0, 0.08, uv.y) * smoothstep(1.0, 0.85, abs(x)) * smoothstep(1.0, 0.8, uv.y);
	float outer = smoothstep(0.06, 0.2, f);
	float middle = smoothstep(0.25, 0.42, f);
	float core = smoothstep(0.5, 0.75, f);
	vec3 col = mix(vec3(1.0, 0.16, 0.02), vec3(0.17, 0.01, 0.8), violet) * outer * 0.9;
	col += mix(vec3(1.1, 0.45, 0.06), vec3(0.27, 0.05, 0.75), violet) * middle;
	col += mix(vec3(0.9, 0.75, 0.35), vec3(0.4, 0.3, 0.45), violet) * core;
	ALBEDO = col * 1.1;
}
