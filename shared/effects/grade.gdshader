shader_type canvas_item;
// Light finishing touch for the whole picture: vignette, cool shadows, warm lights.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform float amount = 1.0;
uniform float vignette = 0.26;
uniform float danger = 0.0;

void fragment() {
	vec3 color = texture(screen, SCREEN_UV).rgb;
	float light = dot(color, vec3(0.3, 0.59, 0.11));
	vec3 graded = color * mix(vec3(0.97, 0.98, 1.05), vec3(1.03, 1.0, 0.96), smoothstep(0.05, 0.6, light));
	graded = mix(vec3(light), graded, 1.05);
	vec2 at = (UV - 0.5) * vec2(1.0, 0.92);
	float corner = smoothstep(0.36, 0.78, length(at));
	graded *= 1.0 - corner * vignette;
	graded = mix(graded, vec3(0.5, 0.06, 0.1), corner * danger * (0.35 + 0.1 * sin(TIME * 5.0)));
	// A touch of noise hides bands in dark gradients.
	graded += (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
	COLOR = vec4(mix(color, graded, amount), 1.0);
}
