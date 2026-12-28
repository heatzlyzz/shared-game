shader_type canvas_item;
// The dark around somebody who hides. What they hide in is a real model, see HidingSpot.
uniform float amount = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float edge = length(p * vec2(0.8, 0.9));
	float dark = smoothstep(0.55, 1.35, edge) * 0.8;
	// Blinks shut for a moment while slipping in and out.
	float blink = 1.0 - smoothstep(0.0, 0.5, abs(amount - 0.5) * 1.15);
	COLOR = vec4(0.03, 0.03, 0.07, max(dark * amount, blink));
}
