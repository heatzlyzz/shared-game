shader_type spatial;
// A window with a whole room behind it, drawn on one flat pane. UV is the place on the pane in meters from its middle,
// UV2 is (dice, kind): kind 0 is somebody's home, 1 a shop, 2 a room where the light is off (but not everybody asleep).

varying vec3 look;
varying flat vec2 room;

float hash(float p) { return fract(sin(p * 127.1 + 3.7) * 43758.5453); }

void vertex() {
	vec3 out_way = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), out_way));
	vec3 way = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD;
	look = vec3(dot(way, right), way.y, -dot(way, out_way));
	room = UV2;
}

float box(vec2 p, vec2 middle, vec2 half_size) { vec2 d = abs(p - middle) - half_size; return step(max(d.x, d.y), 0.0); }
float disc(vec2 p, vec2 middle, vec2 radius) { return step(length((p - middle) / radius), 1.0); }

vec3 wallpaper(vec2 p, float dice, float style) {
	vec3 a = 0.5 + 0.5 * cos(6.2832 * (dice * 3.0 + vec3(0.02, 0.2, 0.42)));
	vec3 color = mix(vec3(0.82, 0.62, 0.4), a, 0.42);
	if (style < 0.33) { color *= 0.88 + 0.14 * step(0.5, fract(p.x * 4.0)); }
	else if (style < 0.66) { vec2 c = fract(vec2(p.x * 4.0 + 0.5 * mod(floor(p.y * 4.0), 2.0), p.y * 4.0)) - 0.5; color = mix(color, color * 1.35 + 0.06, step(length(c), 0.16)); }
	else { vec2 c = abs(fract(p * vec2(3.0, 2.2)) - 0.5); color *= 0.88 + 0.16 * step(c.x + c.y, 0.36); }
	return color;
}

void fragment() {
	float dice = room.x;
	bool is_shop = room.y > 0.5 && room.y < 1.5;
	bool is_dark = room.y > 1.5;
	vec3 size = is_shop ? vec3(1.75, 2.5, 3.6) : vec3(1.55, 2.6, 2.7); // half width, height, depth
	float mirror = hash(dice + 0.31) > 0.5 ? 1.0 : -1.0;
	vec3 q = vec3(UV.x * mirror + (is_shop ? 0.0 : (hash(dice) - 0.5) * 0.5), UV.y + 1.32, 0.0);
	vec3 d = normalize(vec3(look.x * mirror, look.y, max(look.z, 0.03)));
	float tx = (sign(d.x) * size.x - q.x) / (abs(d.x) < 0.001 ? 0.001 : d.x);
	float ty = ((d.y > 0.0 ? size.y : 0.0) - q.y) / (abs(d.y) < 0.001 ? 0.001 : d.y);
	float tz = size.z / d.z;
	float t = min(tz, min(tx, ty));
	vec3 hit = q + d * t;
	float style = hash(dice + 0.77);
	vec3 lamp = vec3(0.75, 1.62, 1.7);
	vec3 color;
	if (t == ty) {
		vec3 rug = mix(vec3(0.6, 0.16, 0.12), vec3(0.16, 0.36, 0.42), step(0.5, hash(dice + 0.2)));
		color = d.y > 0.0 ? vec3(0.86, 0.76, 0.6) : vec3(0.42, 0.22, 0.1) * (0.8 + 0.25 * step(0.08, fract(hit.x * 5.0)));
		if (d.y < 0.0 && length((hit.xz - vec2(0.0, 1.4)) / vec2(1.1, 0.8)) < 1.0) { color = rug; }
	} else {
		vec2 p = vec2(t == tz ? hit.x : hit.z, hit.y);
		color = wallpaper(p, dice, style);
		if (is_shop) { // shelves up to the ceiling, full of colored things
			vec2 cell = vec2(floor(p.x * 5.5), floor(p.y * 2.6));
			vec2 f = vec2(fract(p.x * 5.5), fract(p.y * 2.6));
			float n = hash(cell.x * 1.7 + cell.y * 9.1 + dice * 40.0);
			color = f.y < 0.1 ? vec3(0.5, 0.29, 0.13) : vec3(0.36, 0.2, 0.1);
			if (f.y > 0.1 && f.y < 0.3 + 0.55 * n && f.x > 0.14 && f.x < 0.88) { color = 0.45 + 0.4 * cos(6.2832 * (n * 5.0 + vec3(0.0, 0.3, 0.6))); }
		} else {
			if (p.y < 0.85) { color = mix(color, vec3(0.86, 0.72, 0.52), 0.75) * (p.y > 0.79 ? 1.15 : 0.86 + 0.1 * step(0.1, fract(p.x * 3.0))); }
			if (t == tz) {
				float what = hash(dice + 0.55);
				if (what < 0.4) { // a bookcase
					if (box(p, vec2(-0.62, 0.95), vec2(0.5, 0.95)) > 0.0) {
						vec2 f = vec2(fract(p.x * 14.0), fract(p.y * 2.6));
						float n = hash(floor(p.x * 14.0) + floor(p.y * 2.6) * 7.0 + dice);
						color = f.y < 0.12 || p.x < -1.07 || p.x > -0.17 ? vec3(0.4, 0.21, 0.09) : f.y < 0.55 + 0.35 * n ? 0.4 + 0.35 * cos(6.2832 * (n * 3.0 + vec3(0.0, 0.25, 0.5))) : vec3(0.2, 0.1, 0.05);
					}
				} else if (what < 0.75) { // a door that is not quite shut
					if (box(p, vec2(-0.65, 1.0), vec2(0.46, 1.04)) > 0.0) { color = vec3(0.92, 0.8, 0.6); }
					if (box(p, vec2(-0.65, 0.98), vec2(0.38, 0.98)) > 0.0) { color = p.x > -0.36 ? vec3(0.06, 0.04, 0.06) : vec3(0.5, 0.26, 0.12) * (1.0 - 0.25 * box(p, vec2(-0.7, 1.4), vec2(0.2, 0.32)) - 0.25 * box(p, vec2(-0.7, 0.5), vec2(0.2, 0.3))); }
				} else { // the clock that nobody winds
					if (box(p, vec2(-0.6, 0.95), vec2(0.24, 0.95)) + disc(p, vec2(-0.6, 1.88), vec2(0.27, 0.25)) > 0.0) { color = vec3(0.4, 0.2, 0.08); }
					if (disc(p, vec2(-0.6, 1.62), vec2(0.17)) > 0.0) { color = vec3(0.95, 0.88, 0.7); }
					vec2 swing = p - vec2(-0.6 + 0.09 * sin(TIME * 2.0 + dice * 9.0), 0.8);
					if (box(p, vec2(-0.6, 0.85), vec2(0.13, 0.42)) > 0.0) { color = length(swing) < 0.07 ? vec3(1.0, 0.75, 0.25) : vec3(0.16, 0.08, 0.04); }
				}
				vec2 frame = p - vec2(0.45, 1.62); // a crooked picture
				frame.y += frame.x * 0.09 * (hash(dice + 0.4) - 0.3) * 3.0;
				if (box(frame, vec2(0.0), vec2(0.3, 0.23)) > 0.0) {
					color = vec3(0.78, 0.55, 0.2);
					if (box(frame, vec2(0.0), vec2(0.25, 0.18)) > 0.0) { color = frame.y < -0.03 + 0.05 * sin(frame.x * 13.0 + dice * 20.0) ? vec3(0.25, 0.45, 0.25) : vec3(0.5, 0.7, 0.8); }
				}
			}
		}
	}
	float away = distance(hit, lamp);
	color *= is_shop ? 0.95 : 0.3 + 1.45 / (1.0 + away * away * 0.95);
	// furniture standing halfway: it moves against the wall as you pass by
	if (!is_shop) {
		vec3 m = q + d * (1.55 / d.z);
		if (1.55 / d.z < t) {
			float n = hash(dice + 0.9);
			float pole = box(m.xy, vec2(0.75, 0.75), vec2(0.018, 0.75)) + disc(m.xy, vec2(0.75, 0.04), vec2(0.16, 0.05));
			float shade = step(abs(m.x - 0.75), mix(0.28, 0.15, clamp((m.y - 1.4) / 0.36, 0.0, 1.0))) * step(1.4, m.y) * step(m.y, 1.76);
			if (pole > 0.0) { color = vec3(0.14, 0.08, 0.06); }
			if (shade > 0.0) { color = mix(vec3(2.0, 1.35, 0.7), vec3(2.0, 0.85, 0.6), step(0.5, n)) * (0.85 + 0.15 * step(0.12, fract(m.x * 9.0))); }
			vec2 c = m.xy - vec2(-0.05, 0.0);
			float chair = max(box(c, vec2(0.0, 0.45), vec2(0.42, 0.45)), max(disc(c, vec2(0.0, 0.9), vec2(0.42, 0.2)), max(disc(c, vec2(-0.45, 0.55), vec2(0.13, 0.14)), disc(c, vec2(0.45, 0.55), vec2(0.13, 0.14)))));
			if (chair > 0.0) {
				color = mix(vec3(0.42, 0.13, 0.12), vec3(0.1, 0.3, 0.3), step(0.45, n)) * (0.7 + 0.5 * smoothstep(-0.5, 0.5, c.x)) * (0.9 + 0.12 * step(0.5, fract(c.x * 6.0)));
				if (disc(c, vec2(0.0, 0.92), vec2(0.17, 0.1)) > 0.0) { color = vec3(0.95, 0.88, 0.75) * 0.7; } // a lace cloth for the head
			}
			if (n > 0.6) { // a plant that has seen better days
				vec2 l = m.xy - vec2(-1.0, 0.75);
				float leaf = step(length(l * vec2(1.0, 0.75)), 0.36 * abs(cos(atan(l.x, l.y) * 3.5)));
				if (leaf > 0.0) { color = vec3(0.12, 0.26, 0.1); }
				if (box(m.xy, vec2(-1.0, 0.34), vec2(0.16, 0.2)) > 0.0) { color = vec3(0.55, 0.24, 0.12); }
			}
		}
	}
	vec3 glow = color * vec3(1.3, 1.0, 0.62) * (is_shop ? 1.25 : 1.7);
	if (!is_shop && dice > 0.8 && dice < 0.92) { // someone fell asleep in front of the television
		float cut = hash(floor(TIME * 1.6 + dice * 50.0));
		glow = color * mix(vec3(0.3, 0.55, 1.15), vec3(0.65, 0.7, 1.0), cut) * (0.55 + 0.45 * cut) * (0.94 + 0.06 * sin(TIME * 31.0));
	} else if (!is_shop && dice >= 0.92) { // a bulb with a loose wire
		float now = TIME + dice * 90.0;
		glow *= mod(now, 13.0) < 1.4 && hash(floor(now * 11.0)) > 0.45 ? 0.12 : 1.0;
	}
	if (is_dark) {
		glow = color * vec3(0.05, 0.08, 0.17);
		if (dice > 0.45) { // two eyes, wide awake
			vec2 e = vec2(q.x + d.x * (0.5 / d.z), q.y + d.y * (0.5 / d.z)) - vec2(0.1 + 0.05 * sin(TIME * 0.4 + dice * 20.0), 1.1);
			float lid = mod(TIME + dice * 40.0, 5.3) < 0.18 ? 0.08 : 1.0;
			vec2 one = vec2(abs(e.x) - 0.075, e.y);
			float awake = step(mod(TIME + dice * 70.0, 21.0), 12.0);
			if (length(one / vec2(1.0, lid)) < 0.045 && awake > 0.0) { glow = length(one - vec2(sign(e.x) * 0.0, 0.0)) < 0.016 ? vec3(0.02) : vec3(1.1, 0.85, 0.3); }
		}
	}
	// a slanted streak of moonlight on the glass, and the sky at flat angles
	float flat_view = pow(1.0 - clamp(normalize(look).z, 0.0, 1.0), 4.0);
	float s = UV.x + UV.y * 0.55 + look.x / max(look.z, 0.4) * 0.35;
	float streak = smoothstep(0.02, 0.0, abs(s + 0.12) - 0.1) + smoothstep(0.02, 0.0, abs(s - 0.1) - 0.03);
	ALBEDO = vec3(0.015);
	ROUGHNESS = 0.12;
	EMISSION = mix(glow, vec3(0.12, 0.17, 0.38), flat_view * 0.7) + vec3(0.04, 0.05, 0.085) * streak;
}
