shader_type canvas_item;
// A photo in an old newspaper: gray, printed with small dots, on yellow paper, with a dark frame.

uniform vec2 room = vec2(300.0, 236.0);
const float DOT = 3.6;

void fragment() {
	float light = dot(texture(TEXTURE, UV).rgb, vec3(0.3, 0.59, 0.11));
	vec2 at = UV * room;
	mat2 turn = mat2(vec2(0.707, 0.707), vec2(-0.707, 0.707));
	vec2 cell = fract(turn * at / DOT) - 0.5;
	float size = sqrt(clamp(1.0 - light, 0.0, 1.0)) * 0.72;
	float ink = 1.0 - smoothstep(size - 0.16, size + 0.16, length(cell));
	// Half dots, half a real photo, so that a face stays a face.
	float dark = mix(1.0 - light, ink, 0.4);
	vec2 edge = min(at, room - at);
	dark = max(dark, 1.0 - smoothstep(1.6, 2.4, min(edge.x, edge.y)));
	COLOR = vec4(mix(vec3(0.937, 0.902, 0.816), vec3(0.14, 0.12, 0.11), dark), 1.0);
}
