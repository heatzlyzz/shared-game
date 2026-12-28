shader_type spatial;
render_mode cull_disabled;
// mode 0: still water with rings running outward. mode 1: falling water, streaks that run down the UV's y.

uniform int mode = 0;
varying vec3 at;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { at = VERTEX; }

void fragment() {
	if (mode == 0) {
		float r = length(at.xz);
		vec2 out_way = at.xz / max(r, 0.01);
		float wave = cos(r * 22.0 - TIME * 7.0) * 0.12 * smoothstep(2.3, 1.2, r) + (noise(at.xz * 7.0 + TIME * 0.9) - 0.5) * 0.3;
		NORMAL = normalize((VIEW_MATRIX * vec4(out_way.x * wave, 1.0, out_way.y * wave, 0.0)).xyz);
		float foam = smoothstep(0.62, 0.8, noise(at.xz * 9.0 - out_way * TIME * 1.5)) * smoothstep(0.35, 0.0, abs(r - 1.45));
		ALBEDO = mix(vec3(0.03, 0.2, 0.3), vec3(0.75, 0.9, 0.95), foam * 0.7);
		ALPHA = mix(0.72, 0.95, foam);
		ROUGHNESS = 0.06;
	} else {
		float streak = noise(vec2(UV.x * 90.0, UV.y * 3.0 - TIME * 3.2)) * 0.6 + noise(vec2(UV.x * 34.0, UV.y * 1.6 - TIME * 2.4)) * 0.4;
		ALBEDO = vec3(0.6, 0.82, 0.92);
		ALPHA = smoothstep(0.42, 0.72, streak) * 0.62 + 0.06;
		ROUGHNESS = 0.15;
		EMISSION = vec3(0.05, 0.08, 0.1);
	}
}
