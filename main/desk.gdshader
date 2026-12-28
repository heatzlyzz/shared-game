shader_type canvas_item;
// A wooden table at night, with the light of one lamp on it.

uniform vec2 room = vec2(1152.0, 648.0);
/** Where the light falls, as a part of the table. */
uniform vec2 lamp = vec2(0.42, 0.36);

const float PLANK = 118.0;
const float LONG = 760.0;

float rand(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}

float soft(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(rand(i), rand(i + vec2(1, 0)), f.x), mix(rand(i + vec2(0, 1)), rand(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * room;
	p.y += 1.5 * sin(p.x * 0.011);
	float row = floor(p.y / PLANK);
	float along = p.x + rand(vec2(row, 3.0)) * LONG;
	float id = rand(vec2(row, floor(along / LONG)));
	vec2 in_plank = vec2(mod(along, LONG), mod(p.y, PLANK));
	vec3 wood = mix(vec3(0.33, 0.185, 0.12), vec3(0.45, 0.26, 0.155), id);
	// Grain that bends around knots.
	float bend = soft(vec2(along * 0.006 + id * 31.0, p.y * 0.02));
	float grain = soft(vec2(along * 0.003 + id * 17.0, p.y * 0.055 + bend * 2.6)) * 7.0;
	float line = abs(fract(grain) - 0.5) * 2.0;
	wood *= 1.0 - 0.2 * smoothstep(0.78, 0.9, line);
	wood *= 1.0 + 0.09 * smoothstep(0.25, 0.1, line);
	wood *= 0.95 + 0.1 * soft(vec2(along * 0.03, p.y * 0.7));
	// The gaps between the planks, with a lit edge below.
	float gap = min(min(in_plank.y, PLANK - in_plank.y), min(in_plank.x, LONG - in_plank.x));
	wood *= 1.0 + 0.3 * smoothstep(6.0, 3.0, in_plank.y);
	wood = mix(vec3(0.1, 0.05, 0.06), wood, smoothstep(1.2, 2.6, gap));
	// Two nails at the end of each plank.
	vec2 nail = vec2(min(in_plank.x, LONG - in_plank.x) - 16.0, min(in_plank.y, PLANK - in_plank.y) - 22.0);
	wood = mix(wood, vec3(0.13, 0.08, 0.09), smoothstep(4.6, 3.6, length(nail)));
	wood = mix(wood, vec3(0.62, 0.5, 0.42), smoothstep(1.9, 1.0, length(nail + 1.0)));
	float light = smoothstep(1.05, 0.05, length((UV - lamp) * vec2(1.0, 0.8)));
	vec3 warm = wood * vec3(1.75, 1.5, 1.15);
	vec3 night = wood * vec3(0.42, 0.45, 0.85) + vec3(0.0, 0.004, 0.03);
	COLOR = vec4(mix(night, warm, light), 1.0);
}
