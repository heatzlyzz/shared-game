shader_type spatial;
// Front lawn with a stone path from the door to the drive.

varying vec3 world;
uniform float path_x = 3.95;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = world.xz;
	float n = noise(p * 1.3) * 0.6 + noise(p * 7.0) * 0.4;
	vec3 color = mix(vec3(0.045, 0.115, 0.05), vec3(0.09, 0.19, 0.075), n);
	ROUGHNESS = 0.95;
	float aside = abs(p.x - path_x);
	if (p.y > 16.8 && p.y < 23.0) {
		color = vec3(0.055, 0.06, 0.075) * (0.75 + 0.5 * noise(p * 14.0));
		if (abs(p.y - 19.9) < 0.07 && fract(p.x * 0.45) < 0.55) { color = vec3(0.62, 0.6, 0.5); }
		ROUGHNESS = 0.6;
	} else if (aside < 1.9 && p.y > 7.4) {
		color = vec3(0.2, 0.2, 0.22) * (0.8 + 0.3 * noise(p * 9.0));
	} else if (aside < 0.8) {
		vec2 tile = vec2(p.x * 1.25, p.y * 1.6);
		tile.x += 0.5 * mod(floor(tile.y), 2.0);
		vec2 f = abs(fract(tile) - 0.5);
		color = mix(vec3(0.33, 0.27, 0.22), vec3(0.09, 0.1, 0.08), smoothstep(0.42, 0.48, max(f.x, f.y))) * (0.8 + 0.4 * hash(floor(tile)));
	}
	ALBEDO = color;
}
