// Helpers shared by the house shaders.
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;

vec3 to_linear(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float cloud(vec2 p) {
	return texture(noise_tex, p).r;
}

// Tilts the normal as if the surface had this height (in metres).
vec3 bump(vec3 n, vec3 vertex, float height) {
	vec3 dx = dFdx(vertex);
	vec3 dy = dFdy(vertex);
	vec3 r1 = cross(dy, n);
	vec3 r2 = cross(n, dx);
	float det = dot(dx, r1);
	vec3 grad = sign(det) * (dFdx(height) * r1 + dFdy(height) * r2);
	return normalize(abs(det) * n - grad);
}

// 1 up close, 0 far away: hides fine detail before it starts to shimmer.
float near_fade(vec3 vertex, float reach) {
	return clamp(1.0 - length(vertex) / reach, 0.0, 1.0);
}

// Tilts the normal by a normal map, without needing tangents on the mesh.
vec3 relief(vec3 n, vec3 vertex, vec2 uv, vec3 map, float strength) {
	vec3 dx = dFdx(vertex);
	vec3 dy = dFdy(vertex);
	vec2 du = dFdx(uv);
	vec2 dv = dFdy(uv);
	vec3 a = cross(dy, n);
	vec3 b = cross(n, dx);
	vec3 t = a * du.x + b * dv.x;
	vec3 s = a * du.y + b * dv.y;
	float size = inversesqrt(max(max(dot(t, t), dot(s, s)), 1e-20));
	vec2 slope = (map.xy * 2.0 - 1.0) * strength;
	float up = sqrt(max(0.05, 1.0 - min(1.0, dot(slope, slope))));
	return normalize(t * size * slope.x - s * size * slope.y + n * up);
}
