shader_type canvas_item;
// What a cheap camera under the ceiling makes of a dark house: two inks, grain, lines and a bent picture.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 dark : source_color = vec3(0.055, 0.07, 0.15);
uniform vec3 pale : source_color = vec3(1.0, 0.95, 0.80);
uniform float bend = 0.05;
uniform float slip = 0.0; // 1 = the picture tears, just after switching cameras
uniform float tick = 0.0; // changes a few times a second, so the grain does not boil

float grain(vec2 at) {
	return fract(sin(dot(at, vec2(12.9898, 78.233)) + tick * 7.13) * 43758.5453);
}

void fragment() {
	vec2 v = UV - 0.5;
	vec2 uv = 0.5 + v * (1.0 - bend * 0.5 + bend * 2.0 * dot(v, v));
	float row = floor(UV.y * 60.0);
	uv.x += slip * 0.09 * (grain(vec2(row, 3.0)) - 0.5) * step(0.45, grain(vec2(row, 9.0)));
	vec3 c = texture(screen, uv).rgb;
	c.r = texture(screen, uv + vec2(0.0016, 0.0)).r;
	c.b = texture(screen, uv - vec2(0.0016, 0.0)).b;
	float light = pow(clamp(dot(c, vec3(0.34, 0.52, 0.14)), 0.0, 1.0), 0.66) * 1.16;
	vec3 ink = mix(dark, pale, smoothstep(0.0, 1.0, light));
	vec3 look = mix(ink, c * 1.25 + 0.03, 0.3);
	look *= 0.95 + 0.05 * sin(UV.y / SCREEN_PIXEL_SIZE.y * 2.1);
	look += 0.10 * (grain(floor(UV / SCREEN_PIXEL_SIZE / 2.0)) - 0.5);
	look += 0.035 * smoothstep(0.05, 0.0, abs(fract(TIME * 0.11) - UV.y));
	look *= 1.0 - 1.05 * dot(v, v);
	COLOR = vec4(look, 1.0);
}
