shader_type spatial;
// A bedsheet with somebody in it who is not there. The mesh is only a grid: UV.x goes once around, UV.y from the top to the hem.
render_mode cull_disabled, shadows_disabled, diffuse_lambert_wrap, specular_disabled;

uniform vec3 cloth : source_color = vec3(0.86, 0.94, 1.0);
uniform vec3 deep : source_color = vec3(0.36, 0.45, 0.85);
uniform float strength : hint_range(0.0, 1.0) = 1.0;
// 1 lifts both arms, for a proper BOO.
uniform float arms = 0.25;
uniform float mouth = 0.2;
// Squeezed small by a flashlight.
uniform float shy = 0.0;
// How far the hem trails behind.
uniform float drag = 0.0;
varying vec2 at;
varying float fold;

float bump(float x, float wide) {
	return exp(-x * x / (wide * wide));
}

vec3 sheet(vec2 uv) {
	float a = (uv.x - 0.5) * TAU;
	float v = uv.y;
	float r;
	float y;
	if (v < 0.3) {
		float turn = v / 0.3 * PI * 0.5;
		r = 0.27 * sin(turn);
		y = 1.36 + 0.28 * cos(turn);
	} else {
		float t = (v - 0.3) / 0.7;
		r = mix(0.27, 0.5, pow(t, 0.8)) - 0.035 * bump(t - 0.09, 0.09);
		y = 1.36 - 1.12 * t;
	}
	float loose = smoothstep(0.38, 1.0, v);
	r *= 1.0 + loose * (0.12 * sin(a * 9.0 + 0.6 * sin(TIME * 1.1)) + 0.05 * sin(a * 4.0 + TIME * 1.7));
	y += loose * loose * (0.07 * sin(a * 6.0 + TIME * 2.1) + 0.03 * sin(a * 11.0 - TIME * 1.3));
	vec3 way = vec3(sin(a), 0.0, cos(a));
	vec3 p = way * r + vec3(0.0, y, 0.0);
	for (float s = -1.0; s < 2.0; s += 2.0) {
		float reach = bump(a - s * mix(1.15, 0.75, arms), 0.34) * bump(v - 0.47, 0.1);
		p += (vec3(s * mix(0.75, 0.6, arms), 0.0, mix(0.35, 0.75, arms)) * 0.42 + vec3(0.0, mix(-0.05, 0.42, arms), 0.0)) * reach * (1.0 - shy * 0.8);
	}
	p.z -= drag * loose * loose * 0.45;
	p.x += 0.05 * loose * sin(TIME * 1.4 + v * 3.0);
	p.xz *= 1.0 + shy * 0.12 * sin(TIME * 34.0);
	p.y *= 1.0 - shy * 0.35;
	return p;
}

void vertex() {
	at = UV;
	const float NEAR_BY = 0.006;
	vec3 here = sheet(UV);
	vec2 mid = vec2(UV.x, clamp(UV.y, 0.02, 0.98));
	vec3 around = sheet(mid + vec2(NEAR_BY, 0.0)) - sheet(mid - vec2(NEAR_BY, 0.0));
	vec3 down = sheet(mid + vec2(0.0, NEAR_BY)) - sheet(mid - vec2(0.0, NEAR_BY));
	VERTEX = here;
	NORMAL = normalize(cross(down, around));
	fold = smoothstep(0.38, 1.0, UV.y) * (0.5 - 0.5 * sin((UV.x - 0.5) * TAU * 9.0 + 0.6 * sin(TIME * 1.1)));
}

float hole(vec2 from, vec2 size) {
	return length(from / size) - 1.0;
}

void fragment() {
	// He comes out of nothing from the hat down, and goes the other way.
	float edge = strength * 1.25 - at.y - 0.1 + 0.05 * sin(at.x * TAU * 5.0 + TIME * 3.0) + 0.03 * sin(at.x * TAU * 13.0 - TIME * 4.0);
	if (strength < 0.999 && edge < 0.0) {
		discard;
	}
	float a = (at.x - 0.5) * TAU;
	vec2 face = vec2(a * 0.27, (0.3 - at.y) * 1.35);
	float eyes = min(hole(face - vec2(0.085, 0.052), vec2(0.038, 0.06)), hole(face - vec2(-0.085, 0.052), vec2(0.038, 0.06)));
	float gape = hole(face - vec2(0.0, -0.06 - 0.03 * mouth), vec2(0.03 + 0.045 * mouth, 0.016 + 0.085 * mouth));
	float holes = min(eyes, gape);
	float soft = max(fwidth(holes), 0.02);
	float dark = 1.0 - smoothstep(-soft, soft, holes);
	// A hem with a stitched stripe, like every good bedsheet has.
	float hem = smoothstep(0.006, 0.0, abs(at.y - 0.9) - 0.012) + smoothstep(0.004, 0.0, abs(at.y - 0.925) - 0.004);
	vec3 color = mix(cloth, deep, clamp(fold * 0.6 + smoothstep(0.55, 1.0, at.y) * 0.3 + hem * 0.35, 0.0, 1.0));
	color = mix(color, deep * 0.55, smoothstep(0.5, 0.0, holes) * 0.35);
	color = mix(color, vec3(0.05, 0.04, 0.13), dark);
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = n;
	float rim = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = FRONT_FACING ? color : deep * 0.35;
	ROUGHNESS = 0.95;
	EMISSION = (FRONT_FACING ? color * 0.3 + cloth * rim * 0.4 : deep * 0.12) * (1.0 - dark);
	EMISSION += cloth * 0.9 * smoothstep(0.07, 0.0, edge) * float(strength < 0.999);
}
