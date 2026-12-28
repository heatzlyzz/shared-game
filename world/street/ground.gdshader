shader_type spatial;
// Grass, a round road with an entrance, a pavement, and a path to each front door.

uniform float island = 5.6;
uniform float road = 10.4;
uniform float pavement = 12.6;
uniform float house_step = 1.0471976;
varying vec3 world;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = world.xz;
	float r = length(p);
	float a = atan(p.x, p.y); // 0 at the entrance, on +Z
	float n = noise(p * 1.3) * 0.6 + noise(p * 6.0) * 0.4;
	vec3 color = mix(vec3(0.045, 0.115, 0.05), vec3(0.09, 0.19, 0.075), n);
	float rough = 0.95;
	float entrance = step(0.0, p.y);
	// distance to the middle line of the nearest path; none lies on the entrance road
	float slot = round(a / house_step);
	float turn = a - slot * house_step;
	float aside = abs(sin(turn)) * r;
	bool path = abs(slot) > 0.5 && aside < 1.0 && r > pavement - 0.1 && r < 19.0 && cos(turn) > 0.0;
	bool on_road = (r > island && r < road) || (abs(p.x) < 2.6 && p.y > island);
	bool on_pavement = !on_road && ((r >= road && r < pavement) || (r <= island && r > island - 0.55) || (abs(p.x) < 4.2 && p.y > road));
	if (on_road) {
		color = vec3(0.055, 0.06, 0.075) * (0.75 + 0.5 * noise(p * 14.0));
		rough = 0.55 + 0.3 * n;
		float middle = (island + road) * 0.5;
		bool dash = r < road ? (abs(r - middle) < 0.07 && fract(a * 5.7296) < 0.55) : (abs(p.x) < 0.07 && fract(p.y * 0.45) < 0.55 && entrance > 0.5);
		if (dash) { color = vec3(0.62, 0.6, 0.5); }
	} else if (on_pavement || path) {
		vec2 tile = path ? vec2(r * 1.4, aside * 1.2) : vec2(a * r * 0.9, r * 1.15);
		vec2 f = abs(fract(tile) - 0.5);
		float gap = smoothstep(0.44, 0.49, max(f.x, f.y));
		color = mix(path ? vec3(0.3, 0.23, 0.17) : vec3(0.26, 0.26, 0.29), vec3(0.1), gap) * (0.8 + 0.35 * hash(floor(tile)));
		rough = 0.85;
	}
	ALBEDO = color;
	ROUGHNESS = rough;
}
