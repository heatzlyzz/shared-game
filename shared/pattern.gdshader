shader_type spatial;
// Prints a pattern on a jumper. CUSTOM0 is where a spot was before the body was bent (body_shape.gd), so nothing is stretched twice.

uniform vec3 shirt : source_color = vec3(0.1);
uniform vec3 stripe : source_color = vec3(0.9);
// 0 plain, 1 stripes, 2 wide stripes, 3 dots, 4 checks, 5 stars
uniform int kind = 0;
uniform bool is_sleeve = false;
uniform sampler2D knit : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float knit_depth = 0.0;
varying vec3 at;

void vertex() {
	at = CUSTOM0.xyz;
}

float star(vec2 p, float size) {
	// Below 1 inside. A star is ten straight edges between tips and dents.
	float turn = abs(mod(atan(p.x, p.y) + TAU / 10.0, TAU / 5.0) - TAU / 10.0);
	vec2 q = length(p) * vec2(cos(turn), sin(turn)) / size;
	return q.x + q.y * 1.12;
}

void fragment() {
	vec2 spot;
	if (is_sleeve) {
		// Along the arm, and around it.
		vec3 p = vec3(abs(at.x), at.yz);
		vec3 along = normalize(vec3(0.095, -0.145, 0.0));
		vec3 side = p - along * dot(p, along);
		spot = vec2(atan(side.z, dot(side, vec3(0.836, 0.548, 0.0))) * 0.0713, dot(p, along));
	} else {
		spot = vec2(atan(at.x, at.z) * 0.2005, at.y);
	}
	float on = 0.0;
	if (kind == 1) {
		on = step(0.5, fract(spot.y / 0.088));
	} else if (kind == 2) {
		on = step(0.5, fract(spot.y / 0.19 + 0.2));
	} else if (kind == 3 || kind == 5) {
		vec2 cell = spot / (kind == 3 ? vec2(0.063, 0.055) : vec2(0.09, 0.08));
		float row = floor(cell.y);
		cell.x += 0.5 * mod(row, 2.0);
		vec2 p = (fract(cell) - 0.5) * (kind == 3 ? vec2(0.063, 0.055) : vec2(0.09, 0.08));
		on = kind == 3 ? 1.0 - smoothstep(0.0165, 0.0185, length(p)) : 1.0 - smoothstep(0.95, 1.05, star(p, 0.03));
	} else if (kind == 4) {
		on = mod(floor(spot.x / 0.063) + floor(spot.y / 0.06), 2.0);
	}
	ALBEDO = mix(shirt, stripe, on) * COLOR.rgb;
	ROUGHNESS = 0.95;
	SPECULAR = 0.25;
	NORMAL_MAP = texture(knit, UV).rgb;
	NORMAL_MAP_DEPTH = knit_depth;
}
