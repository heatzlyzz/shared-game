shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Far mountains in moonlight: rock with snow in its folds, white caps, bluer with distance. UV is (ring, height).

const vec3 MOON = vec3(-0.44, 0.78, 0.44);
varying vec3 world;
varying vec3 side;

void vertex() {
	world = VERTEX;
	side = NORMAL;
}

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1137)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	float a = atan(world.x, world.z) * 60.0;
	float folds = noise(vec2(a * 1.1, world.y * 0.05)) * 0.6 + noise(vec2(a * 3.1, world.y * 0.11 + 7.0)) * 0.4;
	float white = smoothstep(0.42, 0.52, UV.y + (folds - 0.5) * 0.85);
	float light = 0.42 + 0.58 * clamp(abs(dot(normalize(side), MOON)), 0.0, 1.0);
	vec3 rock = vec3(0.055, 0.075, 0.17) * (0.7 + 0.6 * folds);
	vec3 snow = vec3(0.36, 0.44, 0.72);
	vec3 color = mix(rock, snow, white) * light;
	color = mix(color, vec3(0.065, 0.1, 0.25), 0.15 + UV.x * 0.3);
	ALBEDO = mix(vec3(0.05, 0.075, 0.2), color, smoothstep(0.0, 0.35, UV.y));
}
