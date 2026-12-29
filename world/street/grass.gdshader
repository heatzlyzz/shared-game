shader_type spatial;
render_mode cull_disabled;
// Soft lawn: dark at the root, light at the tip, in broad patches, bending in the wind and away from feet.

uniform vec3 root_color : source_color = vec3(0.13, 0.3, 0.1);
uniform vec3 tip_color : source_color = vec3(0.5, 0.74, 0.27);
uniform vec3 dry_color : source_color = vec3(0.68, 0.72, 0.3);
uniform vec4 walker = vec4(0.0, -100.0, 0.0, 0.9);
varying float high;
varying float patchy;

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1137)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	high = clamp(VERTEX.y / 0.2, 0.0, 1.0);
	patchy = noise(world.xz * 0.35) * 0.6 + noise(world.xz * 1.7) * 0.4;
	float free = VERTEX.y;
	// gusts that run across the lawn
	float gust = 0.5 + 0.5 * sin(TIME * 0.9 - world.x * 0.35 - world.z * 0.2);
	vec3 push = vec3(0.25 + 0.4 * gust, 0.0, 0.12) * free * (0.6 + 0.4 * sin(TIME * 2.6 + world.x * 2.0 + world.z));
	vec2 away = world.xz - walker.xz;
	float near = smoothstep(walker.w, 0.15, length(away)) * step(abs(walker.y - world.y), 1.0);
	push += vec3(away.x, 0.0, away.y) / max(length(away), 0.05) * near * free * 1.4 - vec3(0.0, near * free * 0.6, 0.0);
	VERTEX += (inverse(MODEL_MATRIX) * vec4(push, 0.0)).xyz;
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0));
}

void fragment() {
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 tip = mix(tip_color, dry_color, smoothstep(0.55, 0.85, patchy));
	ALBEDO = mix(root_color, tip, high * high * 0.75 + high * 0.25);
	BACKLIGHT = tip * 0.25;
	ROUGHNESS = 0.9;
	SPECULAR = 0.15;
}
