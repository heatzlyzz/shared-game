shader_type spatial;
// Grass, a round road with an entrance and a crossing, pavements, a path to each front door.
// Pictures come from the shared texture library; this shader decides what lies where.

uniform sampler2D asphalt_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paving_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paving_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D concrete_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float island = 5.6;
uniform float road = 10.4;
uniform float pavement = 12.6;
uniform float house_step = 1.0471976;
// 1 covers everything with snow.
uniform float snow = 0.0;
varying vec3 world;

float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1137)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
// Distance to the nearest border between random cells: cracks.
float crack(vec2 p) {
	vec2 cell = floor(p); float first = 9.0; float second = 9.0;
	for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) {
		vec2 c = cell + vec2(float(x), float(y));
		float d = distance(p, c + 0.5 + 0.42 * (vec2(hash(c), hash(c + 17.0)) * 2.0 - 1.0));
		if (d < first) { second = first; first = d; } else { second = min(second, d); }
	}
	return second - first;
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	TANGENT = vec3(1, 0, 0);
	BINORMAL = vec3(0, 0, -1);
}

void fragment() {
	vec2 p = world.xz;
	p.x -= pow(max(p.y - 54.0, 0.0), 2.0) * 0.018; // the road leaves town round a bend
	float r = length(p);
	float a = atan(p.x, p.y); // 0 at the entrance, on +Z
	float edge = (noise(p * 5.0) - 0.5) * 0.14;
	float broad = noise(p * 0.35) * 0.6 + noise(p * 1.7) * 0.4;

	// grass, with worn and lush places
	vec3 color = texture(grass_c, world.xz * 0.5).rgb * mix(vec3(0.17, 0.5, 0.2), vec3(0.42, 0.72, 0.2), smoothstep(0.25, 0.75, broad)) * 1.05;
	vec3 bumps = texture(grass_n, world.xz * 0.5).rgb;
	float rough = 0.95;
	float depth = 1.0;

	float slot = round(a / house_step);
	float turn = a - slot * house_step;
	float aside = abs(sin(turn)) * r;
	bool path = abs(slot) > 0.5 && aside < 1.05 + edge * 0.6 && r > pavement - 0.1 && r < 18.0 && cos(turn) > 0.0;
	bool on_road = (r > island && r < road) || (abs(p.x) < 2.6 && p.y > island);
	bool on_pavement = !on_road && ((r >= road && r < pavement) || (r <= island && r > island - 0.75) || (abs(p.x) < 4.2 && p.y > road));
	bool gravel = r < 3.5 + edge && !on_pavement;
	if (on_road) {
		color = texture(asphalt_c, p * 0.5).rgb * vec3(0.24, 0.27, 0.36);
		bumps = texture(asphalt_n, p * 0.5).rgb;
		rough = 0.8;
		// darker repair patches with a tar seam
		vec2 q = vec2(a * 8.0, r) * vec2(0.42, 0.5);
		vec2 f = abs(fract(q) - 0.5);
		if (hash(floor(q) + 3.0) > 0.86) {
			float seam = max(f.x * 1.15, f.y);
			color *= seam < 0.36 ? 0.72 : seam < 0.39 ? 0.35 : 1.0;
		}
		float line = smoothstep(0.035, 0.0, crack(p * 0.42)) * smoothstep(0.5, 0.62, noise(p * 0.3 + 9.0));
		color *= 1.0 - 0.65 * line;
		// paint, worn by tyres
		float middle = (island + road) * 0.5;
		float paint = r < road ? step(abs(r - middle), 0.08) * step(fract(a * 5.7296), 0.55) : step(abs(p.x), 0.08) * step(fract(p.y * 0.45), 0.55) * step(17.6, p.y);
		if (p.y > 13.2 && p.y < 15.7 && abs(p.x) < 2.6) { paint = step(0.5, fract(p.x * 0.96 + 0.25)); }
		if (abs(p.y - 16.6) < 0.13 && p.x < 0.0) { paint = 1.0; }
		paint *= smoothstep(0.2, 0.42, noise(p * 7.0) * 0.6 + noise(p * 23.0) * 0.4) * (1.0 - line);
		color = mix(color, vec3(0.78, 0.76, 0.66), paint * 0.88);
		// puddles hold the lamps and the moon
		float near_curb = 1.0 - smoothstep(0.0, 1.6, min(abs(r - road), min(abs(r - island), abs(abs(p.x) - 2.6))));
		float wet = smoothstep(0.62, 0.68, noise(p * 0.75 + 4.0) * 0.8 + 0.2 * noise(p * 2.6) + 0.07 * near_curb);
		color *= 1.0 - 0.6 * wet;
		rough = mix(rough, 0.04, wet);
		depth = 1.0 - wet;
	} else if (path) {
		// big uneven slabs with moss between them
		float row = floor(r * 1.25);
		vec2 tile = vec2(r * 1.25, sin(turn) * r * 0.95 + 0.5 * mod(row, 2.0));
		vec2 f = abs(fract(tile) - 0.5) + (noise(p * 9.0) - 0.5) * 0.05;
		float gap = smoothstep(0.42, 0.46, max(f.x, f.y));
		color = mix(texture(concrete_c, p * 0.5 + hash(floor(tile))).rgb * vec3(1.0, 0.8, 0.6) * (0.72 + 0.4 * hash(floor(tile) + 5.0)), color * 0.55, gap);
		bumps = mix(vec3(0.5, 0.5, 1.0), bumps, gap);
		rough = 0.85;
	} else if (on_pavement) {
		vec2 uv = r < pavement + 0.1 && !(abs(p.x) < 4.2 && p.y > road) ? vec2(a * 6.0, r * 0.5) : p * 0.5;
		color = texture(paving_c, uv).rgb * mix(vec3(0.72, 0.66, 0.64), vec3(0.86, 0.76, 0.66), broad);
		bumps = texture(paving_n, uv).rgb;
		rough = 0.85;
	} else if (gravel) {
		color = texture(concrete_c, p).rgb * vec3(0.95, 0.78, 0.55) * (0.6 + 0.7 * hash(floor(p * 22.0)));
		bumps = vec3(0.5 + 0.35 * (hash(floor(p * 22.0) + 1.0) - 0.5), 0.5 + 0.35 * (hash(floor(p * 22.0) + 2.0) - 0.5), 1.0);
	} else {
		// soil where grass meets stone
		float border = min(min(abs(r - pavement), abs(r - island + 0.75)), abs(r - 3.5));
		if (abs(slot) > 0.5 && r > pavement && r < 18.0) { border = min(border, abs(aside - 1.05)); }
		if (p.y > road) { border = min(border, abs(abs(p.x) - 4.2)); }
		color = mix(vec3(0.16, 0.12, 0.07), color, smoothstep(0.0, 0.16, border + edge));
	}
	if (snow > 0.0) {
		float drift_ = noise(p * 0.5 + 3.0) * 0.55 + noise(p * 1.9) * 0.3 + noise(p * 7.0) * 0.15;
		float cover = 1.0;
		if (on_road) {
			float lane = r < road ? min(abs(r - 6.95), abs(r - 9.05)) : min(abs(abs(p.x) - 0.75), abs(abs(p.x) - 1.9));
			float side_ = r < road ? min(road - r, r - island) : 2.6 - abs(p.x);
			cover = smoothstep(0.28, 0.72, drift_ + smoothstep(0.16, 0.6, lane) * 0.42 - 0.16 + smoothstep(0.7, 0.0, side_) * 0.5);
		} else if (path || on_pavement) {
			cover = smoothstep(0.42, 0.66, drift_ + (path ? smoothstep(0.6, 1.0, aside) * 0.4 : 0.02));
		} else {
			cover = 1.0;
		}
		cover *= snow;
		vec3 white = mix(vec3(0.5, 0.6, 0.82), vec3(0.86, 0.92, 1.0), 0.25 + 0.75 * drift_);
		float glint = step(0.9965, hash(floor(p * 34.0))) * smoothstep(26.0, 4.0, length(VERTEX));
		color = mix(color, white + glint * 0.6, cover);
		vec3 lumps = vec3(0.5 + 1.1 * (noise(p * 2.2 + vec2(0.12, 0.0)) - noise(p * 2.2)), 0.5 + 1.1 * (noise(p * 2.2 + vec2(0.0, 0.12)) - noise(p * 2.2)), 1.0);
		bumps = mix(bumps, lumps, cover);
		rough = mix(rough, 0.72 - 0.5 * glint, cover);
		depth = mix(depth, 1.0, cover);
	}
	ALBEDO = color;
	ROUGHNESS = rough;
	NORMAL_MAP = bumps;
	NORMAL_MAP_DEPTH = depth;
}
