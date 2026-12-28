shader_type spatial;
render_mode shadows_disabled;
// A frozen puddle with a wobbly edge, cracks and bubbles.

instance uniform float dice = 0.0;

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1137) + dice); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float turn = atan(p.y, p.x);
	float wide = 0.82 + 0.08 * sin(turn * 3.0 + dice * 20.0) + 0.05 * sin(turn * 5.0 + dice * 47.0) + 0.02 * sin(turn * 11.0);
	float inside = wide - length(p);
	float line = smoothstep(0.03, 0.0, abs(noise(p * 3.2 + 4.0) - 0.5)) * 0.6 + smoothstep(0.02, 0.0, abs(noise(p * 6.0 + 9.0) - 0.5)) * 0.3;
	float rim = smoothstep(0.11, 0.0, inside);
	ALBEDO = mix(vec3(0.42, 0.72, 0.9), vec3(0.9, 0.97, 1.0), clamp(line + rim + 0.25 * noise(p * 14.0), 0.0, 1.0));
	ROUGHNESS = mix(0.05, 0.6, rim);
	SPECULAR = 0.8;
	EMISSION = vec3(0.05, 0.12, 0.17) * (0.5 + line);
	ALPHA = smoothstep(0.0, 0.02, inside) * mix(0.62, 0.95, rim);
}
