shader_type spatial;
// The quay: big worn stones in rows, a road of setts down the middle, puddles, and weed along the water.

uniform sampler2D stone_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 world;
varying vec3 out_;

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1137)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	out_ = mat3(MODEL_MATRIX) * NORMAL;
}

void fragment() {
	bool is_top = out_.y > 0.5;
	vec2 p = is_top ? world.xz : vec2(world.x + world.z, world.y);
	bool road = is_top && abs(p.x) < 2.7 && p.y > 11.4;
	bool edge = is_top && p.y < 9.7;
	vec2 size = edge ? vec2(1.5, 0.7) : road ? vec2(0.42, 0.3) : is_top ? vec2(1.15, 0.78) : vec2(1.3, 0.42);
	vec2 q = (p - vec2(0.0, edge ? 9.0 : 0.0)) / size;
	q.x += 0.5 * mod(floor(q.y), 2.0) + (hash(vec2(floor(q.y), 3.0)) - 0.5) * 0.5;
	vec2 id = floor(q);
	vec2 f = fract(q) - 0.5;
	vec2 rim = (0.5 - abs(f)) * size;
	float joint = smoothstep(0.012, 0.05, min(rim.x, rim.y));
	float tone = hash(id + (road ? 40.0 : 0.0));
	vec3 warm = mix(vec3(0.38, 0.36, 0.38), vec3(0.6, 0.52, 0.44), tone);
	if (road) { warm = mix(vec3(0.2, 0.22, 0.31), vec3(0.36, 0.36, 0.45), tone); }
	if (edge) { warm = mix(vec3(0.5, 0.47, 0.44), vec3(0.66, 0.6, 0.52), tone); }
	if (!is_top) { warm = mix(vec3(0.24, 0.26, 0.3), vec3(0.4, 0.38, 0.38), tone); }
	vec3 color = mix(warm * 0.25, warm * (0.55 + 0.9 * texture(stone_c, p * 0.6).r), joint);
	// weed and salt where the sea reaches
	float weed = is_top ? smoothstep(11.0, 9.0, p.y) * smoothstep(0.45, 0.7, noise(p * 1.6)) * (1.0 - joint * 0.6) : smoothstep(-0.25, -0.9, p.y + noise(p * 2.0) * 0.4);
	color = mix(color, vec3(0.1, 0.24, 0.13), weed * 0.75);
	// painted line for the truck, and a hopscotch somebody finished
	float puddle = is_top ? smoothstep(0.6, 0.68, noise(p * 0.42 + 4.0) * 0.75 + noise(p * 1.3) * 0.25) : 0.0;
	color *= 1.0 - 0.55 * puddle;
	ALBEDO = color;
	ROUGHNESS = mix(0.78 - 0.2 * tone, 0.06, puddle);
	vec2 slope = f * (1.0 - smoothstep(0.0, 0.14, min(rim.x, rim.y))) * 0.55 + (hash(id + 9.0) - 0.5) * 0.06;
	slope *= 1.0 - puddle;
	vec3 bent = is_top ? normalize(vec3(slope.x, 1.0, slope.y)) : normalize(out_ + vec3(slope.x, slope.y, slope.x) * 0.7);
	NORMAL = normalize((VIEW_MATRIX * vec4(bent, 0.0)).xyz);
	SPECULAR = 0.45;
}
