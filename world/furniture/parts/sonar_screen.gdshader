shader_type spatial;
render_mode unshaded, cull_back;
// The sonar screen: rings, a beam that goes round, and dots that light up when the beam passes them.

// x, y on the screen (-1 to 1), how bright, kind: 0 a burglar, 1 the owner, 2 the dog
uniform vec4 dots[8];
uniform float ping = 0.0;   // 0 to 1 while a sweep is on its way
uniform float muted = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.5); }

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	float r = length(p);
	if (r > 1.0) discard;
	vec3 green = vec3(0.35, 1.0, 0.45);
	vec3 color = vec3(0.015, 0.1, 0.05);
	for (int i = 1; i < 4; i++)
		color += green * 0.16 * smoothstep(0.018, 0.004, abs(r - float(i) * 0.3));
	color += green * 0.1 * (smoothstep(0.012, 0.003, abs(p.x)) + smoothstep(0.012, 0.003, abs(p.y)));
	float beam = mod(TIME * 1.7, TAU);
	float behind = mod(beam - atan(p.x, p.y) + TAU, TAU);
	color += green * (0.34 * exp(-behind * 2.4) + 0.5 * smoothstep(0.03, 0.0, behind));
	for (int i = 0; i < 8; i++) {
		if (dots[i].z <= 0.0) continue;
		vec2 at = dots[i].xy;
		float since = mod(beam - atan(at.x, at.y) + TAU, TAU);
		float size = dots[i].w > 0.5 && dots[i].w < 1.5 ? 0.12 : 0.085;
		float glow = smoothstep(size, size * 0.45, length(p - at)) + 0.35 * smoothstep(size * 2.4, 0.0, length(p - at));
		vec3 tint = dots[i].w > 1.5 ? vec3(1.0, 0.85, 0.35) : (dots[i].w > 0.5 ? vec3(1.0, 0.45, 0.25) : vec3(0.75, 1.0, 0.8));
		color += tint * glow * dots[i].z * (0.6 + 0.9 * exp(-since * 0.7));
	}
	color += green * step(0.001, ping) * smoothstep(0.09, 0.0, abs(r - ping)) * 0.9;
	// tea in the wires: snow
	color = mix(color, green * 0.5 * hash(floor(UV * 70.0) + floor(TIME * 18.0)), muted * 0.85);
	color += 0.05 * smoothstep(0.08, 0.0, abs(p.x + p.y * 0.6 - 0.5));
	color *= mix(1.0, 0.35, smoothstep(0.8, 1.0, r)) * (0.93 + 0.07 * sin(UV.y * 260.0));
	ALBEDO = color * 1.25;
}
