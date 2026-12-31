shader_type spatial;
render_mode unshaded;
// The fishing channel: a boat, a hook, and fish that never bite. On the old television.
varying vec3 at;

void vertex() {
	at = VERTEX;
}

float fish(vec2 p) {
	float body = length(p * vec2(1.0, 1.9)) - 0.034;
	float tail = max(abs(p.y) - (p.x - 0.028) * 0.9, p.x - 0.058);
	return min(body, max(tail, 0.026 - p.x));
}

void fragment() {
	vec2 p = at.xy - vec2(-0.145, 0.355); // the middle of the glass, in meters
	p.x += 0.0016 * sin(p.y * 260.0 + TIME * 9.0);
	float sea = 0.045 + 0.006 * sin(p.x * 40.0 + TIME * 2.0);
	vec3 color = mix(vec3(0.98, 0.72, 0.42), vec3(0.45, 0.72, 0.95), smoothstep(0.05, 0.2, p.y));
	color = mix(color, vec3(1.0, 0.95, 0.7), step(length(p - vec2(0.2, 0.12)), 0.035));
	vec2 boat = p - vec2(0.03 * sin(TIME * 0.4) - 0.1, sea + 0.012 + 0.004 * sin(TIME * 2.0));
	float hull = max(abs(boat.x) - 0.085 - boat.y * 0.5, abs(boat.y) - 0.017);
	color = mix(color, vec3(0.78, 0.22, 0.18), step(hull, 0.0));
	color = mix(color, vec3(0.2, 0.18, 0.28), step(length(boat - vec2(-0.01, 0.055)), 0.017) + step(max(abs(boat.x + 0.01) - 0.014, abs(boat.y - 0.028)  - 0.016), 0.0));
	color = mix(color, vec3(0.95, 0.75, 0.25), step(max(abs(boat.x + 0.01) - 0.028, abs(boat.y - 0.068) - 0.005), 0.0));
	if (p.y < sea) {
		color = mix(vec3(0.05, 0.2, 0.42), vec3(0.12, 0.5, 0.66), smoothstep(-0.2, 0.05, p.y));
		color += 0.05 * step(0.93, sin(p.x * 30.0 + p.y * 60.0 + TIME));
		for (int i = 0; i < 4; i++) {
			float n = float(i);
			vec2 q = p - vec2(0.42 - mod(TIME * (0.07 + 0.025 * n) + n * 0.31, 0.84), -0.03 - 0.042 * n + 0.008 * sin(TIME * 3.0 + n));
			color = mix(color, vec3(1.0, 0.55 + 0.1 * n, 0.2 + 0.18 * n), step(fish(q), 0.0));
		}
	}
	vec2 line = p - vec2(boat.x * 0.0 + 0.03 * sin(TIME * 0.4) + 0.02, 0.0);
	color = mix(color, vec3(0.95), step(abs(line.x), 0.0016) * step(p.y, 0.1) * step(-0.09 + 0.03 * sin(TIME * 1.3), p.y));
	color *= 0.86 + 0.14 * sin(p.y * 900.0);
	color *= 1.0 - 1.6 * dot(p * vec2(0.7, 1.2), p * vec2(0.7, 1.2));
	color += 0.12 * smoothstep(0.03, 0.0, abs(p.y + 0.22 - mod(TIME * 0.11, 0.5)));
	ALBEDO = color * 1.25;
}
