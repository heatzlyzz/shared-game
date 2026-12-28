shader_type canvas_item;
// Round magnifying glass with a brass rim.

uniform sampler2D photo : filter_linear;
uniform vec2 center = vec2(0.5);
uniform vec2 span = vec2(0.1);

void fragment() {
	vec2 offset = UV - 0.5;
	float radius = length(offset) * 2.0;
	float edge = fwidth(radius);
	vec2 at = center + offset * span;
	vec3 color = texture(photo, at).rgb;
	if (at.x < 0.0 || at.y < 0.0 || at.x > 1.0 || at.y > 1.0) {
		color = vec3(0.03, 0.03, 0.06);
	}
	color += 0.12 * smoothstep(0.5, 0.0, length(offset - vec2(-0.2, -0.24)) * 3.0);
	vec3 brass = mix(vec3(0.45, 0.28, 0.08), vec3(1.0, 0.82, 0.42), 0.5 - offset.y - offset.x * 0.4);
	color = mix(color, brass, smoothstep(0.92 - edge, 0.92, radius));
	COLOR = vec4(color, 1.0 - smoothstep(1.0 - edge, 1.0, radius));
}
