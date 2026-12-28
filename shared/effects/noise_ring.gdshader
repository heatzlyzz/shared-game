shader_type spatial;
// A ring of sound that travels over floors, walls and furniture alike.
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform float progress = 0.0;
uniform float strength = 0.4;
uniform float reach = 2.0;
uniform vec3 tint : source_color = vec3(0.7, 0.75, 1.0);
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

void fragment() {
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_texture, SCREEN_UV).r, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz / view.w, 1.0)).xyz;
	float far = distance(world, NODE_POSITION_WORLD);
	float front = reach * progress;
	float gap = front - far;
	float width = 0.035 + reach * 0.012;
	float line = exp(-gap * gap / (width * width));
	float second = exp(-pow((gap - width * 5.0) / width, 2.0)) * 0.35;
	float trail = step(0.0, gap) * exp(-gap / (0.12 + reach * 0.08)) * 0.18;
	ALBEDO = tint;
	ALPHA = clamp((line + second + trail) * strength * (1.0 - progress * progress), 0.0, 1.0) * step(far, reach * 1.05);
	// Not on the hands, right in front of the eyes.
	ALPHA *= smoothstep(0.9, 1.4, -view.z / view.w);
}
