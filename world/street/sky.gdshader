shader_type sky;
// Night sky: big moon, stars, a milky band, drifting clouds with silver edges, now and then a shooting star.

// 1 shows northern lights.
uniform float aurora = 0.0;

// whole-number arithmetic, because clouds would show square seams with sin()
float hash(vec3 p) {
	uvec3 v = uvec3(ivec3(floor(p)) + 4096);
	uint n = v.x * 1597334677u ^ v.y * 3812015801u ^ v.z * 2798796415u;
	n = (n ^ (n >> 15u)) * 2246822519u;
	return float((n ^ (n >> 13u)) & 0xffffffu) / 16777215.0;
}
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(vec3(i, 0.0)), hash(vec3(i + vec2(1, 0), 0.0)), f.x), mix(hash(vec3(i + vec2(0, 1), 0.0)), hash(vec3(i + vec2(1, 1), 0.0)), f.x), f.y);
}
float cloud(vec2 p) {
	float sum = 0.0; float size = 0.5;
	for (int i = 0; i < 5; i++) { sum += noise(p) * size; p = p * 2.07 + 11.3; size *= 0.5; }
	return sum;
}

void sky() {
	vec3 d = EYEDIR;
	float up = clamp(d.y, 0.0, 1.0);
	vec3 moon = normalize(vec3(-0.45, 0.5, -0.74));
	float away = distance(d, moon);
	vec3 color = mix(vec3(0.13, 0.18, 0.4), vec3(0.012, 0.03, 0.115), pow(up, 0.5));
	color += vec3(0.32, 0.17, 0.12) * exp(-up * 9.0) * 0.3; // glow of the town
	if (!AT_CUBEMAP_PASS) {
		float band = exp(-pow(dot(d, normalize(vec3(0.7, 0.35, -0.6))) * 3.2, 2.0));
		color += vec3(0.1, 0.11, 0.2) * band * cloud(d.xz * 5.0 / (0.4 + up)) * smoothstep(0.05, 0.4, up);
		for (int layer = 0; layer < 2; layer++) {
			float grid = layer == 0 ? 42.0 : 100.0;
			vec3 cell = floor(d * grid);
			vec3 star = normalize(cell + 0.5 + (vec3(hash(cell), hash(cell + 3.0), hash(cell + 7.0)) - 0.5) * 0.6);
			float size = (layer == 0 ? 0.0026 : 0.0014) * (0.6 + 0.8 * hash(cell + 5.0));
			float bright = step(0.982 - 0.015 * band, hash(cell + 11.0)) * smoothstep(size, size * 0.2, distance(d, star));
			color += bright * mix(vec3(0.75, 0.85, 1.0), vec3(1.0, 0.86, 0.66), hash(cell + 2.0)) * (0.65 + 0.35 * sin(TIME * 2.0 + hash(cell + 9.0) * 40.0)) * smoothstep(0.02, 0.25, d.y) * 1.5;
		}
		float when = floor(TIME / 17.0);
		float t = fract(TIME / 17.0) * 17.0;
		vec3 from = normalize(vec3(hash(vec3(when)) - 0.5, 0.75, -0.7));
		vec3 way = normalize(vec3(hash(vec3(when + 4.0)) - 0.5, -0.35, 0.1));
		vec3 at = d - from;
		float along = dot(at, way);
		float head = t * 0.75;
		color += vec3(1.0, 0.95, 0.85) * step(t, 0.9) * smoothstep(0.0035, 0.0, length(at - way * along)) * smoothstep(head - 0.22, head, along) * step(along, head) * 1.6;
	}
	if (aurora > 0.0 && d.y > 0.03) {
		// three curtains of light that fold and drift
		for (int k = 0; k < 3; k++) {
			float far = 1.0 + float(k) * 0.55;
			vec2 p = d.xz / (d.y + 0.16) * far * 0.5;
			float fold = p.y + 0.55 + 0.4 * float(k) + 0.42 * sin(p.x * 1.5 + TIME * 0.07 + float(k) * 2.0) + 0.3 * (noise(vec2(p.x * 2.2 - TIME * 0.09, float(k) * 9.0)) - 0.5);
			float curtain = exp(-max(fold, 0.0) * 9.0) * smoothstep(-0.55, 0.0, fold);
			float rays = 0.45 + 0.55 * noise(vec2(p.x * 17.0 + TIME * 0.35, TIME * 0.12 + float(k)));
			float shimmer = 0.55 + 0.45 * sin(p.x * 0.9 - TIME * 0.16 + float(k));
			vec3 hue = mix(vec3(0.12, 0.95, 0.55), vec3(0.55, 0.25, 0.95), clamp(-fold * 2.1, 0.0, 1.0));
			color += hue * curtain * rays * shimmer * smoothstep(0.03, 0.2, d.y) * aurora * 0.42;
		}
	}
	// moon with seas and craters, on a slightly shaded ball
	vec3 side = normalize(cross(moon, vec3(0, 1, 0)));
	vec2 m = vec2(dot(d - moon, side), dot(d - moon, cross(side, moon))) / 0.078;
	float ball = smoothstep(1.0, 0.95, length(m)) * step(0.0, dot(d, moon));
	float seas = smoothstep(0.42, 0.62, noise(m * 2.1 + 3.0) * 0.7 + noise(m * 5.0) * 0.3);
	float pits = smoothstep(0.2, 0.15, distance(m, vec2(0.35, 0.3))) + smoothstep(0.13, 0.1, distance(m, vec2(-0.42, -0.36))) + smoothstep(0.1, 0.07, distance(m, vec2(0.1, -0.55)));
	color = mix(color, vec3(1.0, 0.95, 0.78) * (1.35 - 0.22 * seas - 0.14 * pits) * (1.0 - 0.3 * dot(m, m) * 0.6), ball);
	color += vec3(0.32, 0.36, 0.5) * exp(-away * 6.0) * 0.6 * (1.0 - ball);
	// clouds
	if (d.y > 0.01) {
		vec2 p = d.xz / (d.y + 0.22) * 1.15 + vec2(TIME * 0.006, TIME * 0.002);
		float n = cloud(p);
		float cover = smoothstep(0.5, 0.68, n) * smoothstep(0.01, 0.16, d.y);
		float rim = clamp((n - cloud(p + (moon.xz / (moon.y + 0.22) - d.xz / (d.y + 0.22)) * 0.06)) * 4.0, 0.0, 1.0);
		vec3 puff = mix(vec3(0.1, 0.135, 0.29), vec3(0.24, 0.27, 0.44), rim) + vec3(0.65, 0.65, 0.6) * exp(-away * 3.6) * (0.3 + 0.7 * rim);
		color = mix(color, puff, cover * (0.82 - 0.45 * ball));
	}
	color = mix(color, vec3(0.03, 0.06, 0.1), smoothstep(0.0, -0.08, d.y)); // dark land below the horizon
	COLOR = color;
}
