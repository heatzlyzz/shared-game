shader_type spatial;
// Soft disc and dashed ring on the surface under the ghost.
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;

uniform vec3 tint : source_color = vec3(0.55, 1.0, 0.75);
uniform float strength = 1.0;

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	float turn = atan(at.y, at.x) / TAU + TIME * 0.03;
	float dash = smoothstep(0.1, 0.2, abs(fract(turn * 12.0) - 0.5));
	float ring = smoothstep(0.075, 0.03, abs(far - 0.88)) * dash;
	float fill = smoothstep(0.86, 0.3, far) * 0.28;
	ALBEDO = tint;
	ALPHA = (ring * 0.75 + fill) * strength;
}
