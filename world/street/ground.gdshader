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
// 1 lays a lane out to the left and one to the right, along X.
uniform float lanes = 1.0;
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

// Stones with a domed top: gives the shade of the gap in x, and the slope in yz. p counts stones.
vec3 dome(vec2 p, float gap) {
	vec2 f = fract(p) - 0.5;
	vec2 e = smoothstep(0.5 - gap, 0.5 - gap * 3.4, abs(f));
	return vec3(e.x * e.y, f * (1.0 - e) * 2.6 + f * 0.5);
}
// Rows of overlapping fans, like the ones pavers lay with small stones: which fan (xy), how far from its foot, and the angle.
vec4 fan(vec2 p) {
	vec4 best = vec4(0.0, 0.0, 9.0, 0.0);
	float row = floor(p.y * 4.0);
	for (int k = 0; k <= 2; k++) {
		float y = row - float(k);
		float x = floor(p.x + 0.5 * mod(y, 2.0)) + 0.5 - 0.5 * mod(y, 2.0);
		vec2 d = p - vec2(x, y * 0.25);
		if (length(d) < 0.5) { best = vec4(x, y, length(d), atan(d.x, d.y)); }
	}
	return best;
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
	vec3 color = texture(grass_c, world.xz * 0.5).rgb * mix(vec3(0.19, 0.46, 0.16), vec3(0.42, 0.66, 0.2), smoothstep(0.25, 0.75, broad)) * 1.0;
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
	float along_lane = p.y - (abs(p.x) > 26.0 ? sin((abs(p.x) - 26.0) * 0.11) * 2.2 : 0.0);
	bool lane_ = lanes > 0.5 && r > pavement - 0.05 && abs(along_lane) < 1.45 + edge * 0.5 && abs(p.x) < 70.0;
	path = path && !lane_;
	if (on_road) {
		color = texture(asphalt_c, p * 0.5).rgb * vec3(0.24, 0.27, 0.36);
		bumps = texture(asphalt_n, p * 0.5).rgb;
		rough = 0.8;
		bool ring_ = r < road;
		bool bay = ring_ && r > 8.92;
		if (ring_) {
			// cobbles laid in circles, small ones in the parking bays
			float step_ = bay ? 0.245 : 0.33;
			float row = floor(r / step_);
			float count = floor(6.2832 * (row + 0.5) * step_ / (bay ? 0.27 : 0.42));
			vec2 q = vec2((a / 6.2832 + 0.5) * count + 0.5 * mod(row, 2.0) + (hash(vec2(row, 4.0)) - 0.5) * 0.4, r / step_);
			vec3 stone = dome(q, 0.055);
			float tone = hash(floor(q) + 7.0);
			vec3 tint_ = bay ? mix(vec3(0.42, 0.25, 0.22), vec3(0.6, 0.38, 0.29), tone) : mix(vec3(0.2, 0.22, 0.32), vec3(0.37, 0.37, 0.47), tone);
			if (!bay && tone > 0.93) { tint_ = vec3(0.45, 0.33, 0.33); }
			color = mix(vec3(0.07, 0.065, 0.075), tint_ * (0.55 + texture(concrete_c, p * 0.9).r), stone.x);
			vec2 out_ = p / max(r, 0.01);
			vec2 slope = vec2(out_.y, -out_.x) * stone.y + out_ * stone.z;
			bumps = vec3(0.5 + slope.x * 0.3, 0.5 - slope.y * 0.3, 1.0);
			rough = 0.62;
		}
		// darker repair patches with a tar seam
		vec2 q = vec2(a * 8.0, r) * vec2(0.42, 0.5);
		vec2 f = abs(fract(q) - 0.5);
		if (!ring_ && hash(floor(q) + 3.0) > 0.86) {
			float seam = max(f.x * 1.15, f.y);
			color *= seam < 0.36 ? 0.72 : seam < 0.39 ? 0.35 : 1.0;
		}
		float line = ring_ ? 0.0 : smoothstep(0.035, 0.0, crack(p * 0.42)) * smoothstep(0.5, 0.62, noise(p * 0.3 + 9.0));
		color *= 1.0 - 0.65 * line;
		// paint, worn by tyres
		float bay_side = abs(slot - a / house_step) * r * house_step;
		float paint = ring_ ? step(abs(r - 8.92), 0.055) * step(1.75, bay_side) + float(bay) * step(abs(bay_side - 1.75), 0.055) : step(abs(p.x), 0.08) * step(fract(p.y * 0.45), 0.55) * step(17.6, p.y);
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
	} else if (on_pavement || lane_) {
		bool around = on_pavement && r < pavement + 0.1 && !(abs(p.x) < 4.2 && p.y > road);
		vec2 q = around ? vec2(a * 11.0 / 1.0472 * 0.95493, (r - island) * 1.02) : vec2(p.x, p.y) * 1.02;
		float rim = around && r > road ? min(r - road, pavement - r) : around ? 1.0 : on_pavement ? min(abs(p.x) - 2.6, 4.2 - abs(p.x)) : 1.45 - abs(along_lane);
		vec3 stone; float tone; vec3 tint_;
		if (rim < 0.3) {
			// a border of long dark stones
			vec2 k = around ? vec2(a * r * 2.4, rim / 0.3) : vec2((lane_ ? p.x : p.y) * 2.4, rim / 0.3);
			stone = dome(k, 0.05); tone = hash(floor(k) + 2.0);
			tint_ = mix(vec3(0.24, 0.3, 0.36), vec3(0.34, 0.41, 0.46), tone);
		} else {
			vec4 f = fan(q);
			float ring2 = floor(f.z * 10.0);
			vec2 k = vec2(f.w * (ring2 + 0.6) * 1.05, f.z * 10.0);
			stone = dome(k, 0.09); tone = hash(floor(k) + f.xy * 13.0);
			float kind = hash(f.xy + 0.7);
			tint_ = kind < 0.4 ? vec3(0.7, 0.45, 0.36) : kind < 0.75 ? vec3(0.82, 0.64, 0.45) : vec3(0.62, 0.47, 0.5);
			if (ring2 > 3.5) { tint_ = vec3(0.8, 0.7, 0.57); }
			tint_ *= 0.78 + 0.36 * tone;
		}
		color = mix(tint_ * 0.42, tint_ * (0.5 + texture(concrete_c, p * 0.8).r * 0.95), stone.x);
		bumps = vec3(0.5 + stone.y * 0.22, 0.5 - stone.z * 0.22, 1.0);
		rough = 0.72;
	} else if (gravel) {
		color = texture(concrete_c, p).rgb * vec3(0.95, 0.78, 0.55) * (0.6 + 0.7 * hash(floor(p * 22.0)));
		bumps = vec3(0.5 + 0.35 * (hash(floor(p * 22.0) + 1.0) - 0.5), 0.5 + 0.35 * (hash(floor(p * 22.0) + 2.0) - 0.5), 1.0);
	} else {
		// soil where grass meets stone
		float border = min(min(abs(r - pavement), abs(r - island + 0.75)), abs(r - 3.5));
		if (abs(slot) > 0.5 && r > pavement && r < 18.0) { border = min(border, abs(aside - 1.05)); }
		if (p.y > road) { border = min(border, abs(abs(p.x) - 4.2)); }
		if (lanes > 0.5 && r > pavement) { border = min(border, abs(abs(along_lane) - 1.45)); }
		color = mix(vec3(0.16, 0.12, 0.07), color, smoothstep(0.0, 0.16, border + edge));
	}
	if (snow > 0.0) {
		float drift_ = noise(p * 0.5 + 3.0) * 0.55 + noise(p * 1.9) * 0.3 + noise(p * 7.0) * 0.15;
		float cover = 1.0;
		if (on_road) {
			float lane = r < road ? min(abs(r - 6.95), abs(r - 9.05)) : min(abs(abs(p.x) - 0.75), abs(abs(p.x) - 1.9));
			float side_ = r < road ? min(road - r, r - island) : 2.6 - abs(p.x);
			cover = smoothstep(0.28, 0.72, drift_ + smoothstep(0.16, 0.6, lane) * 0.42 - 0.16 + smoothstep(0.7, 0.0, side_) * 0.5);
		} else if (path || on_pavement || lane_) {
			cover = smoothstep(0.46, 0.68, drift_ + (path ? smoothstep(0.6, 1.0, aside) * 0.4 : lane_ ? smoothstep(0.8, 1.4, abs(along_lane)) * 0.4 : -0.05));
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
