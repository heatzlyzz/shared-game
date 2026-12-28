shader_type canvas_item;
// Everything outside a burglar's flashlight beam is night blue.
uniform float open = 1.0;
uniform float aspect = 1.78;
uniform vec3 ink : source_color = vec3(0.08, 0.1, 0.22);
uniform vec3 rim : source_color = vec3(1.0, 0.78, 0.25);

void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float far = length(p) + 0.012 * sin(atan(p.y, p.x) * 9.0 + open * 5.0);
	float hole = open * (length(vec2(aspect, 1.0)) * 0.5 + 0.12);
	float cover = smoothstep(hole - 0.003, hole + 0.003, far);
	float edge = smoothstep(hole + 0.022, hole + 0.016, far) * step(0.002, open);
	float stripe = smoothstep(0.49, 0.51, abs(fract((p.x * 0.35 + p.y) * 5.0 + TIME * 0.12) - 0.5) * 2.0);
	vec3 cloth = ink * mix(1.0, 1.35, stripe);
	COLOR = vec4(mix(cloth, rim, edge * cover), cover);
}
