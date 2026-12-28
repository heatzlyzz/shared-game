shader_type sky;
// Night sky with a big moon, stars and a soft glow at the horizon.

float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }

void sky() {
	vec3 d = EYEDIR;
	float up = clamp(d.y, 0.0, 1.0);
	vec3 color = mix(vec3(0.16, 0.14, 0.3), vec3(0.018, 0.03, 0.09), pow(up, 0.45));
	vec3 cell = floor(d * 90.0);
	vec3 star = normalize(cell + 0.5 + (vec3(hash(cell), hash(cell + 3.0), hash(cell + 7.0)) - 0.5) * 0.6);
	float bright = step(0.985, hash(cell + 11.0)) * smoothstep(0.0035, 0.0, distance(d, star));
	color += bright * (0.5 + 0.5 * sin(TIME * 2.0 + hash(cell) * 40.0)) * smoothstep(0.02, 0.25, d.y) * 1.4;
	vec3 moon = normalize(vec3(-0.45, 0.5, -0.74));
	float away = distance(d, moon);
	color += vec3(0.95, 0.9, 0.72) * smoothstep(0.078, 0.074, away) * (0.9 - 0.18 * step(distance(d, moon + vec3(0.025, 0.018, 0.0)), 0.02) - 0.14 * step(distance(d, moon + vec3(-0.03, -0.012, 0.0)), 0.014));
	color += vec3(0.3, 0.32, 0.45) * exp(-away * 7.0) * 0.55;
	COLOR = color;
}
