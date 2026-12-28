shader_type spatial;
// A lit window with a room behind it: wallpaper, floor, a door or picture, and a lamp near the ceiling.

const vec3 ROOM = vec3(2.3, 2.7, 2.4);
varying vec3 spot;
varying vec3 face;
varying vec3 look;

float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }

void vertex() {
	spot = VERTEX;
	face = NORMAL;
	look = VERTEX - (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	bool sideways = abs(face.x) > abs(face.z);
	vec3 p = sideways ? spot.zyx : spot;
	vec3 d = normalize(sideways ? look.zyx : look);
	float inward = sideways ? -sign(face.x) : -sign(face.z);
	vec3 cell = vec3(floor(p.x / ROOM.x + 0.5), floor((p.y - 0.3) / ROOM.y), sideways ? 5.0 : 1.0);
	float dice = hash(cell);
	// p in the room: x from -1.15 to 1.15, y from 0 up, z from 0 at the glass to 2.4 at the back
	vec3 q = vec3(p.x - cell.x * ROOM.x, p.y - 0.3 - cell.y * ROOM.y, 0.0);
	vec3 way = vec3(d.x, d.y, max(d.z * inward, 0.02));
	float tx = (sign(way.x) * ROOM.x * 0.5 - q.x) / (abs(way.x) < 0.001 ? 0.001 : way.x);
	float ty = ((way.y > 0.0 ? ROOM.y : 0.0) - q.y) / (abs(way.y) < 0.001 ? 0.001 : way.y);
	float tz = ROOM.z / way.z;
	float t = min(tz, min(tx, ty));
	vec3 hit = q + way * t;
	vec3 paper = dice < 0.35 ? vec3(0.85, 0.5, 0.25) : dice < 0.7 ? vec3(0.75, 0.62, 0.32) : vec3(0.62, 0.42, 0.36);
	vec3 color;
	if (t == ty) {
		color = way.y > 0.0 ? vec3(0.95, 0.8, 0.58) : vec3(0.4, 0.2, 0.09);
	} else {
		float u = t == tz ? hit.x : hit.z;
		color = paper * (0.86 + 0.14 * step(0.5, fract(u * 4.5)));
		if (hit.y < 0.9) { color = vec3(0.78, 0.6, 0.38) * (hit.y > 0.84 ? 1.15 : 0.9); }
		if (t == tz && dice > 0.5) {
			vec2 f = abs(vec2(hit.x - 0.3, hit.y - 1.6));
			if (f.x < 0.32 && f.y < 0.25) { color = f.x < 0.26 && f.y < 0.19 ? vec3(0.2, 0.36, 0.42) + 0.25 * step(hit.y, 1.55 + 0.08 * sin(hit.x * 12.0)) : vec3(0.36, 0.18, 0.07); }
		} else if (t == tz && abs(hit.x + 0.35) < 0.42 && hit.y < 2.05) {
			color = abs(hit.x + 0.35) < 0.35 && hit.y < 1.98 ? vec3(0.34, 0.17, 0.08) : vec3(0.8, 0.66, 0.46);
		}
	}
	float from_lamp = distance(hit, vec3(0.0, ROOM.y - 0.7, ROOM.z * 0.55));
	color *= 0.35 + 1.5 / (1.0 + from_lamp * from_lamp * 1.3);
	ALBEDO = vec3(0.02);
	ROUGHNESS = 0.12;
	EMISSION = color * vec3(1.35, 1.02, 0.66) * (0.85 + 0.3 * hash(cell + 7.0));
}
