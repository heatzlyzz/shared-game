@tool
extends RefCounted
## Collects simple shapes and bakes them into one mesh with a surface per material.
## Vertex colour carries the piece's colour; its alpha is a random number the
## shaders use so that no two boards or cushions look the same.

const MATERIAL_DIR := "res://world/materials/%s.tres"
## Glowing or see-through things that must not block light.
const NO_SHADOW := ["glass", "glow", "shade", "flame", "night_sky", "picture"]

var _surfaces := {}
var _rng := RandomNumberGenerator.new()


class Surface:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()

	func add(v: Vector3, n: Vector3, uv: Vector2, c: Color) -> void:
		verts.append(v)
		normals.append(n)
		uvs.append(uv)
		colors.append(c)

	func quad(a: int, b: int, c: int, d: int) -> void:
		indices.append_array([a, b, c, a, c, d])


func _init(random_seed := 1) -> void:
	_rng.seed = random_seed


static func turn(pos: Vector3, degrees := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(degrees * PI / 180.0), pos)


## Box centred on `pos`, with rounded edges when `radius` is above zero.
func box(mat: String, size: Vector3, pos: Vector3, color := Color.WHITE,
		radius := 0.006, degrees := Vector3.ZERO) -> void:
	var s := _surface(mat)
	var xf := turn(pos, degrees)
	var tint := _tint(color)
	var half := size * 0.5
	var r := minf(radius, minf(half.x, minf(half.y, half.z)) * 0.98)
	var seg := 0 if r <= 0.0 else (1 if r < 0.02 else 4)
	var inner := half - Vector3.ONE * r
	var steps: Array[PackedFloat32Array] = []
	for d in 3:
		var line := PackedFloat32Array()
		if seg == 0:
			line = PackedFloat32Array([-half[d], half[d]])
		else:
			for k in seg + 1:
				line.append(-inner[d] - r * tan(PI * 0.25 * (1.0 - float(k) / seg)))
			for k in range(seg, -1, -1):
				line.append(inner[d] + r * tan(PI * 0.25 * (1.0 - float(k) / seg)))
		steps.append(line)
	var longest := size.max_axis_index()
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		var nu := steps[u].size()
		var nv := steps[v].size()
		for side: float in [-1.0, 1.0]:
			var first := s.verts.size()
			for i in nu:
				for j in nv:
					var p := Vector3.ZERO
					p[axis] = half[axis] * side
					p[u] = steps[u][i]
					p[v] = steps[v][j]
					var n := Vector3.ZERO
					n[axis] = side
					if seg > 0:
						var core := p.clamp(-inner, inner)
						n = (p - core).normalized()
						p = core + n * r
					var uv := Vector2(p[u], p[v])
					if axis != longest:
						uv = Vector2(p[longest], p[3 - axis - longest])
					s.add(xf * p, xf.basis * n, uv, tint)
			for i in nu - 1:
				for j in nv - 1:
					var a := first + i * nv + j
					if side > 0.0:
						s.quad(a, a + 1, a + nv + 1, a + nv)
					else:
						s.quad(a, a + nv, a + nv + 1, a + 1)


## Spins a side view (x = radius, y = height, from bottom to top) around Y.
func lathe(mat: String, profile: PackedVector2Array, pos: Vector3, color := Color.WHITE,
		sides := 20, degrees := Vector3.ZERO) -> void:
	lathe_at(mat, profile, turn(pos, degrees), color, sides)


func lathe_at(mat: String, profile: PackedVector2Array, xf: Transform3D,
		color := Color.WHITE, sides := 20) -> void:
	var s := _surface(mat)
	var tint := _tint(color)
	var flat: Array[Vector2] = []
	for k in profile.size() - 1:
		var d := profile[k + 1] - profile[k]
		flat.append(Vector2(d.y, -d.x).normalized())
	for k in flat.size():
		var n0 := flat[k]
		var n1 := flat[k]
		if k > 0 and flat[k - 1].dot(flat[k]) > 0.7:
			n0 = (flat[k - 1] + flat[k]).normalized()
		if k < flat.size() - 1 and flat[k + 1].dot(flat[k]) > 0.7:
			n1 = (flat[k + 1] + flat[k]).normalized()
		var first := s.verts.size()
		for i in sides + 1:
			var a := TAU * i / sides
			var out := Vector3(cos(a), 0, sin(a))
			for e: Array in [[profile[k], n0], [profile[k + 1], n1]]:
				var p: Vector2 = e[0]
				var n: Vector2 = e[1]
				s.add(xf * (out * p.x + Vector3.UP * p.y), xf.basis * (out * n.x + Vector3.UP * n.y),
						Vector2(p.y + p.x, a * maxf(profile[k].x, 0.02)), tint)
		for i in sides:
			var b := first + i * 2
			s.quad(b, b + 2, b + 3, b + 1)


## Solid cylinder or cone standing on `pos`.
func cylinder(mat: String, r_bottom: float, r_top: float, height: float, pos: Vector3,
		color := Color.WHITE, sides := 20, degrees := Vector3.ZERO) -> void:
	var b := minf(0.004, height * 0.2)
	lathe(mat, PackedVector2Array([Vector2(0, 0), Vector2(r_bottom - b, 0), Vector2(r_bottom, b),
			Vector2(r_top, height - b), Vector2(r_top - b, height), Vector2(0, height)]),
			pos, color, sides, degrees)


func ball(mat: String, radius: float, pos: Vector3, color := Color.WHITE,
		squash := Vector3.ONE, sides := 16) -> void:
	var profile := PackedVector2Array()
	for k in 9:
		var a := PI * (k / 8.0 - 0.5)
		profile.append(Vector2(cos(a), sin(a)) * radius)
	lathe_at(mat, profile, Transform3D(Basis.from_scale(squash), pos), color, sides)


## Round bar between two points.
func rod(mat: String, from: Vector3, to: Vector3, radius: float, color := Color.WHITE,
		sides := 10, end_radius := -1.0) -> void:
	var up := (to - from).normalized()
	var helper := Vector3.RIGHT if absf(up.x) < 0.9 else Vector3.FORWARD
	var x := helper.cross(up).normalized()
	var tip := radius if end_radius < 0.0 else end_radius
	lathe_at(mat, PackedVector2Array([Vector2(0, 0), Vector2(radius, 0),
			Vector2(tip, from.distance_to(to)), Vector2(0, from.distance_to(to))]),
			Transform3D(Basis(x, up, x.cross(up)), from), color, sides)


## Flat picture-like rectangle facing +Z, with UV going from 0 to 1.
func quad(mat: String, size: Vector2, pos: Vector3, color := Color.WHITE,
		degrees := Vector3.ZERO) -> void:
	var s := _surface(mat)
	var xf := turn(pos, degrees)
	var first := s.verts.size()
	for c: Vector2 in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]:
		s.add(xf * Vector3((c.x - 0.5) * size.x, (c.y - 0.5) * size.y, 0),
				xf.basis.z, Vector2(c.x, 1.0 - c.y), color)
	s.quad(first, first + 1, first + 2, first + 3)


## Free-form surface: `shape` turns (u, v), both 0 to 1, into a point.
func sheet(mat: String, nu: int, nv: int, shape: Callable, color := Color.WHITE,
		xf := Transform3D.IDENTITY) -> void:
	var s := _surface(mat)
	var tint := _tint(color)
	var first := s.verts.size()
	var e := 0.004
	for i in nu + 1:
		for j in nv + 1:
			var u := float(i) / nu
			var v := float(j) / nv
			var p: Vector3 = shape.call(u, v)
			var du: Vector3 = shape.call(minf(u + e, 1.0), v) - shape.call(maxf(u - e, 0.0), v)
			var dv: Vector3 = shape.call(u, minf(v + e, 1.0)) - shape.call(u, maxf(v - e, 0.0))
			var n := du.cross(dv)
			n = n.normalized() if n.length_squared() > 1e-14 else Vector3.UP
			s.add(xf * p, (xf.basis * n).normalized(), Vector2(p.x + p.z, p.y), tint)
	for i in nu:
		for j in nv:
			var a := first + i * (nv + 1) + j
			s.quad(a, a + 1, a + nv + 2, a + nv + 1)


## Stuffed cushion standing in the XY plane.
func pillow(size: Vector2, thickness: float, pos: Vector3, color: Color,
		degrees := Vector3.ZERO, mat := "fabric") -> void:
	for side: float in [1.0, -1.0]:
		var shape := func(u: float, v: float) -> Vector3:
			var x := (u * 2.0 - 1.0) * side
			var y := v * 2.0 - 1.0
			var puff := pow(maxf((1.0 - x * x) * (1.0 - y * y), 0.0), 0.42)
			var pinch := 1.0 - 0.1 * (1.0 - x * x * y * y)
			return Vector3(x * size.x * 0.5 * pinch, y * size.y * 0.5 * pinch,
					side * thickness * 0.5 * puff)
		sheet(mat, 12, 12, shape, color, turn(pos, degrees))


## One arched leaf growing from `pos` in the direction given by `degrees`.
func leaf(length: float, width: float, droop: float, pos: Vector3, color: Color,
		degrees: Vector3) -> void:
	var shape := func(u: float, v: float) -> Vector3:
		var w := width * 0.5 * pow(sin(PI * pow(clampf(u, 0.0, 1.0), 0.75)), 0.8)
		var x := (v * 2.0 - 1.0) * w
		return Vector3(x, absf(x) * 0.35 - droop * u * u, u * length)
	sheet("leaf", 7, 4, shape, color, turn(pos, degrees))


func commit(parent: Node3D) -> Array[Node]:
	var nodes: Array[Node] = []
	for see_through: bool in [false, true]:
		var mesh := ArrayMesh.new()
		for mat: String in _surfaces:
			if (mat in NO_SHADOW) != see_through:
				continue
			var s: Surface = _surfaces[mat]
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = s.verts
			arrays[Mesh.ARRAY_NORMAL] = s.normals
			arrays[Mesh.ARRAY_TEX_UV] = s.uvs
			arrays[Mesh.ARRAY_COLOR] = s.colors
			arrays[Mesh.ARRAY_INDEX] = s.indices
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			mesh.surface_set_material(mesh.get_surface_count() - 1, load(MATERIAL_DIR % mat))
		if mesh.get_surface_count() == 0:
			continue
		var node := MeshInstance3D.new()
		node.mesh = mesh
		if see_through:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node, false, Node.INTERNAL_MODE_BACK)
		nodes.append(node)
	return nodes


func _surface(mat: String) -> Surface:
	if not _surfaces.has(mat):
		_surfaces[mat] = Surface.new()
	return _surfaces[mat]


func _tint(color: Color) -> Color:
	return Color(color, _rng.randf())
