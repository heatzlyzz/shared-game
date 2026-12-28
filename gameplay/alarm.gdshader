shader_type canvas_item;
// Edges of the screen turn red while grandpa is looking at somebody.

uniform float amount = 0.0;

void fragment() {
	float edge = smoothstep(0.35, 0.95, length((UV - 0.5) * vec2(1.25, 1.35)));
	COLOR = vec4(0.95, 0.08, 0.05, edge * amount * (0.75 + 0.25 * sin(TIME * 14.0)));
}
