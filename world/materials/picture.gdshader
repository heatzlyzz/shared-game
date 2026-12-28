shader_type spatial;
#include "common.gdshaderinc"
// Little paintings. COLOR.r picks one: 0 sunset, 0.25 cat, 0.5 shapes, 0.75 moonlit sea, 1 clock face.

float soft(float d) {
	float w = fwidth(d) + 0.002;
	return 1.0 - smoothstep(-w, w, d);
}

vec3 sunset(vec2 p) {
	vec3 c = mix(vec3(0.95, 0.55, 0.25), vec3(0.30, 0.25, 0.45), smoothstep(0.3, 1.0, p.y));
	c = mix(c, vec3(1.0, 0.85, 0.55), soft(length(p - vec2(0.62, 0.55)) - 0.11));
	c = mix(c, vec3(0.42, 0.24, 0.38), soft(p.y - 0.46 - 0.12 * abs(sin(p.x * 5.0 + 0.6))));
	c = mix(c, vec3(0.20, 0.17, 0.30), soft(p.y - 0.30 - 0.12 * abs(sin(p.x * 4.0 + 2.0))));
	return mix(c, vec3(0.10, 0.14, 0.16), soft(p.y - 0.17 - 0.03 * sin(p.x * 9.0)));
}

vec3 cat(vec2 p) {
	vec3 c = mix(vec3(0.42, 0.13, 0.12), vec3(0.62, 0.24, 0.17), p.y);
	vec3 fur = vec3(0.16, 0.15, 0.17);
	vec2 q = vec2(abs(p.x - 0.5), p.y);
	c = mix(c, fur, soft(length((q - vec2(0.0, 0.08)) * vec2(1.0, 0.8)) - 0.27));
	c = mix(c, fur, soft(length((q - vec2(0.0, 0.54)) * vec2(0.9, 1.05)) - 0.175));
	float ear = max(q.y - 0.84 + (q.x - 0.13) * 1.2, max(0.6 - q.y, max(q.x - 0.19, 0.05 - q.x + (q.y - 0.7) * 0.45)));
	c = mix(c, fur, soft(ear));
	c = mix(c, vec3(0.92, 0.88, 0.78), soft(length((q - vec2(0.0, 0.25)) * vec2(1.0, 0.75)) - 0.1));
	c = mix(c, vec3(0.88, 0.70, 0.22), soft(length((q - vec2(0.075, 0.57)) * vec2(1.0, 1.3)) - 0.038));
	c = mix(c, vec3(0.02), soft(length((q - vec2(0.075, 0.57)) * vec2(2.6, 1.0)) - 0.03));
	c = mix(c, vec3(0.80, 0.45, 0.42), soft(length((q - vec2(0.0, 0.49)) * vec2(1.0, 1.4)) - 0.018));
	return mix(c, vec3(0.75, 0.58, 0.25), soft(max(abs(q.y - 0.355) - 0.018, q.x - 0.13)));
}

vec3 shapes(vec2 p) {
	vec3 c = vec3(0.85, 0.79, 0.66);
	c = mix(c, vec3(0.78, 0.36, 0.20), soft(length(p - vec2(0.36, 0.64)) - 0.2));
	c = mix(c, vec3(0.18, 0.33, 0.36), soft(max(length(p - vec2(0.62, 0.36)) - 0.25, 0.36 - p.y)));
	c = mix(c, vec3(0.86, 0.65, 0.27), soft(max(abs(p.x - 0.3) - 0.07, abs(p.y - 0.25) - 0.14)));
	return mix(c, vec3(0.12), soft(abs(p.x * 0.6 - p.y + 0.28) - 0.006));
}

vec3 sea(vec2 p) {
	vec3 c = mix(vec3(0.25, 0.40, 0.52), vec3(0.06, 0.12, 0.25), p.y);
	c = mix(c, vec3(0.95, 0.92, 0.78), soft(length(p - vec2(0.5, 0.74)) - 0.09));
	vec3 water = vec3(0.07, 0.19, 0.28);
	float glint = step(0.62, cloud(vec2(p.x * 0.25, p.y * 2.5))) * soft(abs(p.x - 0.5) - 0.13);
	water = mix(water, vec3(0.75, 0.78, 0.68), glint);
	c = mix(c, water, soft(p.y - 0.42));
	c = mix(c, vec3(0.85, 0.80, 0.70), soft(max(abs(p.x - 0.27 - (0.62 - p.y) * 0.2) - (0.62 - p.y) * 0.33, 0.43 - p.y)) * step(p.y, 0.62));
	return mix(c, vec3(0.35, 0.16, 0.10), soft(max(abs(p.y - 0.41) - 0.018, abs(p.x - 0.28) - 0.08)));
}

vec3 clock(vec2 p) {
	vec2 q = p - 0.5;
	float r = length(q);
	float a = atan(q.x, q.y);
	vec3 c = vec3(0.90, 0.85, 0.72);
	float tick = abs(fract(a / 6.2832 * 12.0 + 0.5) - 0.5) * r * 0.52;
	c = mix(c, vec3(0.1), soft(max(tick - 0.008, abs(r - 0.38) - 0.04)));
	vec2 h = vec2(sin(1.05), cos(1.05));
	vec2 m = vec2(sin(0.35), cos(0.35));
	c = mix(c, vec3(0.08), soft(length(q - h * clamp(dot(q, h), 0.0, 0.2)) - 0.016));
	c = mix(c, vec3(0.08), soft(length(q - m * clamp(dot(q, m), 0.0, 0.31)) - 0.011));
	return mix(c, vec3(0.7, 0.5, 0.2), soft(r - 0.03));
}

void fragment() {
	vec2 p = vec2(UV.x, 1.0 - UV.y);
	p += (vec2(cloud(p * 0.6), cloud(p * 0.6 + 0.4)) - 0.5) * 0.02 * step(COLOR.r, 0.9);
	int pick = int(round(COLOR.r * 4.0));
	vec3 c = pick == 0 ? sunset(p) : pick == 1 ? cat(p) : pick == 2 ? shapes(p) : pick == 3 ? sea(p) : clock(p);
	float brush = cloud(p * vec2(1.4, 2.6));
	ALBEDO = to_linear(c) * (0.8 + 0.4 * brush);
	ROUGHNESS = 0.55;
	NORMAL = bump(NORMAL, VERTEX, brush * 0.0015 * near_fade(VERTEX, 4.0));
}
