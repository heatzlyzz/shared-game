shader_type spatial;
// Harbor water at night: lazy cartoon waves, bright rims where they meet, and the moon broken into flakes.

varying vec3 at;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

vec2 cell(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float near = 9.0;
	float second = 9.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 c = vec2(float(x), float(y));
			float h = hash(i + c);
			vec2 spot = c + 0.5 + 0.38 * sin(TIME * 0.5 + 6.28 * vec2(h, fract(h * 17.3))) - f;
			float far = length(spot);
			if (far < near) { second = near; near = far; } else if (far < second) { second = far; }
		}
	}
	return vec2(near, second - near);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += 0.035 * sin(at.x * 0.7 + TIME * 0.9) + 0.03 * sin(at.z * 0.9 - TIME * 0.7);
}

void fragment() {
	vec2 p = at.xz * vec2(0.5, 1.15) + vec2(TIME * 0.05, 0.12 * sin(at.x * 0.5 + TIME * 0.4));
	vec2 big = cell(p);
	float away = length(at - CAMERA_POSITION_WORLD);
	float rim = smoothstep(0.09, 0.02, big.y) * smoothstep(34.0, 8.0, away);
	rim *= smoothstep(0.35, 0.8, 0.5 + 0.5 * sin(at.x * 1.1 + 2.0 * sin(at.z * 0.8 + TIME * 0.3)));
	float swell = 0.5 + 0.5 * sin(at.x * 0.35 + at.z * 0.6 + TIME * 0.5);
	vec3 deep = mix(vec3(0.02, 0.09, 0.17), vec3(0.03, 0.17, 0.26), swell);
	ALBEDO = mix(deep, vec3(0.16, 0.42, 0.52), rim * 0.55);
	float flake = step(0.86, hash(floor(p) + floor(TIME * 0.8))) * smoothstep(0.12, 0.06, big.x);
	EMISSION = vec3(0.7, 0.8, 1.0) * flake * 0.22;
	ROUGHNESS = 0.25;
	SPECULAR = 0.6;
}
