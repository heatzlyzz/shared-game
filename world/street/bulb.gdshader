shader_type spatial;
render_mode unshaded, fog_disabled;
// A glass bulb on the Christmas tree. The colours breathe in turns, and a wave of light climbs the tree.

uniform vec3 color : source_color = vec3(1.0, 0.7, 0.25);
uniform float phase = 0.0;
// 1 right after something has shaken the tree
uniform float shaken = 0.0;
varying float high;

void vertex() {
	high = VERTEX.y;
}

void fragment() {
	float breath = 0.5 + 0.5 * sin(TIME * 1.15 + phase);
	float wave = 0.5 + 0.5 * sin(TIME * 0.8 - high * 1.5);
	float light = mix(0.5, 2.7, breath * 0.65 + wave * 0.35);
	light = mix(light, 0.3 + 2.4 * step(0.5, fract(TIME * 5.0 + phase * 0.6)), shaken);
	float rim = 0.55 + 0.45 * abs(dot(NORMAL, VIEW));
	ALBEDO = color * light * rim + vec3(0.35) * color * pow(rim, 6.0);
}
