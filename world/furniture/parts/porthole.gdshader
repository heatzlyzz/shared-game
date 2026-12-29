shader_type spatial;
render_mode unshaded, cull_back;
// The harbor at night through a round window: moon, stars, rolling water, and now and then a curious fish.

instance uniform float dice = 0.3;
instance uniform float tilt = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.5); }

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	if (dot(p, p) > 1.0) discard;
	float s = sin(tilt), c = cos(tilt);
	vec2 q = vec2(c * p.x + s * p.y, -s * p.x + c * p.y);
	float t = TIME;
	float line = -0.12 + 0.05 * sin(t * 0.8 + dice * 6.0) + 0.035 * sin(q.x * 5.0 + t * 1.3 + dice * 9.0);
	vec3 sky = mix(vec3(0.16, 0.22, 0.44), vec3(0.05, 0.08, 0.22), clamp(q.y * 1.1, 0.0, 1.0));
	vec2 grid = floor(q * 13.0);
	vec2 at = fract(q * 13.0) - 0.5;
	sky += step(0.86, hash(grid + floor(dice * 30.0))) * smoothstep(0.16, 0.05, length(at)) * vec3(0.8, 0.8, 0.65);
	vec2 moon = q - vec2(mix(-0.4, 0.4, dice), 0.45);
	sky = mix(sky, vec3(1.0, 0.93, 0.7), smoothstep(0.2, 0.185, length(moon)));
	sky += 0.16 * vec3(1.0, 0.9, 0.6) * smoothstep(0.55, 0.15, length(moon));
	vec3 water = mix(vec3(0.05, 0.24, 0.36), vec3(0.02, 0.1, 0.2), clamp((line - q.y) * 1.3, 0.0, 1.0));
	float shine = step(0.62, sin(q.y * 38.0 + t * 1.6) * 0.5 + 0.5) * smoothstep(0.16, 0.02, abs(moon.x + 0.03 * sin(q.y * 25.0 + t * 2.0)));
	water += shine * vec3(0.5, 0.46, 0.3);
	// the fish swims past and looks in
	float swim = mod(t * 0.13 + dice * 5.0, 5.0) * 2.0 - 1.6;
	vec2 fish = q - vec2(swim, -0.52 + 0.03 * sin(t * 3.0));
	float body = length(fish * vec2(1.0, 1.7));
	float tail = step(abs(fish.y), -(fish.x + 0.14) * 0.9) * step(-0.32, fish.x);
	water = mix(water, vec3(0.93, 0.52, 0.22), max(step(body, 0.2), tail));
	float eye = length(fish - vec2(0.08, 0.035));
	water = mix(water, vec3(0.98), step(eye, 0.05));
	water = mix(water, vec3(0.04), step(length(fish - vec2(0.09, 0.03)), 0.025));
	vec3 color = q.y > line ? sky : water;
	color = mix(color, vec3(0.75, 0.9, 0.92), smoothstep(0.03, 0.012, abs(q.y - line)) * 0.7);
	// a thick, slightly dirty glass
	color += 0.07 * smoothstep(0.05, 0.0, abs(p.x + p.y * 0.6 - 0.35)) + 0.05 * smoothstep(0.1, 0.0, abs(p.x + p.y * 0.6 - 0.55));
	color *= mix(1.0, 0.45, smoothstep(0.72, 1.0, length(p)));
	ALBEDO = color;
}
