shader_type spatial;
// Ice: clear and dark when you look down into it, bright along the edges, with cracks and the marks of skates.

uniform vec3 color : source_color = vec3(0.55, 0.8, 0.95);
varying vec3 world;
varying vec3 up;

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1137)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float flat_ = step(0.9, up.y);
	vec2 p = world.xz;
	float deep = noise(p * 0.9) * 0.6 + noise(p * 2.7) * 0.4;
	float crack = smoothstep(0.018, 0.0, abs(noise(p * 0.9 + 5.0) - 0.5)) + 0.6 * smoothstep(0.012, 0.0, abs(noise(p * 2.1 + 9.0) - 0.5));
	// skate marks go round the middle
	float r = length(p) + 0.12 * sin(atan(p.x, p.y) * 3.0) + 0.05 * sin(atan(p.x, p.y) * 7.0);
	float skates = smoothstep(0.05, 0.0, abs(fract(r * 5.0) - 0.5)) * smoothstep(0.45, 0.7, noise(p * 1.3 + 2.0)) * 0.55;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	vec3 pond = mix(vec3(0.07, 0.2, 0.36), color, 0.22 + 0.5 * deep) + (crack * 0.5 + skates) * vec3(0.55, 0.65, 0.7);
	vec3 block = color * (0.62 + 0.3 * noise(world.xy * 3.0 + world.zz)) + edge * 0.5;
	ALBEDO = mix(block, pond, flat_);
	EMISSION = mix(color * (0.05 + edge * 0.22), vec3(0.0), flat_);
	ROUGHNESS = mix(0.18, 0.07 + 0.4 * min(crack + skates, 1.0), flat_);
	SPECULAR = 0.75;
}
