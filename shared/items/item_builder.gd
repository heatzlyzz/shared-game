extends RefCounted
## Collects simple shapes and joins them into one mesh, with one surface per material.
## Rotations are in degrees. Sizes are in metres.

var _groups := {}


## Joins everything added so far into a single mesh.
func finish() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for material: Material in _groups:
		var group: Dictionary = _groups[material]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = group["points"]
		arrays[Mesh.ARRAY_NORMAL] = group["normals"]
		arrays[Mesh.ARRAY_TEX_UV] = group["uvs"]
		arrays[Mesh.ARRAY_INDEX] = group["indices"]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(mesh.get_surface_count() - 1, material)
	return mesh


func ball(radii: Vector3, material: Material, at: Vector3, turn := Vector3.ZERO, segments := 28) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = segments
	mesh.rings = maxi(segments / 2, 4)
	add_mesh(mesh, material, at, turn, radii)


## A cylinder or cone standing on Y, centered on `at`.
func cylinder(top: float, bottom: float, height: float, material: Material, at: Vector3, turn := Vector3.ZERO, segments := 28) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	add_mesh(mesh, material, at, turn)


## A ring lying flat. `thickness` is the radius of the ring's own tube.
func ring(radius: float, thickness: float, material: Material, at: Vector3, turn := Vector3.ZERO, stretch := Vector3.ONE) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - thickness
	mesh.outer_radius = radius + thickness
	mesh.rings = 40
	mesh.ring_segments = 12
	add_mesh(mesh, material, at, turn, stretch)


## A box with soft edges.
func soft_box(size: Vector3, radius: float, material: Material, at: Vector3, turn := Vector3.ZERO, steps := 4) -> void:
	var half := size / 2.0
	radius = minf(radius, minf(half.x, minf(half.y, half.z)))
	var inner := half - Vector3.ONE * radius
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for axis in 3:
		var side_a := (axis + 1) % 3
		var side_b := (axis + 2) % 3
		var stops_a := _soft_stops(half[side_a], radius, steps)
		var stops_b := _soft_stops(half[side_b], radius, steps)
		for facing: float in [-1.0, 1.0]:
			var first := points.size()
			for a in stops_a:
				for b in stops_b:
					var outer := Vector3.ZERO
					outer[axis] = half[axis] * facing
					outer[side_a] = a
					outer[side_b] = b
					var core := outer.clamp(-inner, inner)
					var normal := (outer - core).normalized()
					points.append(core + normal * radius)
					normals.append(normal)
					uvs.append(Vector2(a, b))
			_grid(indices, first, stops_a.size(), stops_b.size())
	_add(points, normals, uvs, indices, material, _place(at, turn), true)


## Spins an outline of (radius, height) points around Y, like clay on a potter's wheel.
## List the outside from bottom to top. `ridges` adds that many soft ribs of depth `ridge_depth`.
func lathe(outline: PackedVector2Array, material: Material, at := Vector3.ZERO, turn := Vector3.ZERO, stretch := Vector3.ONE, segments := 40, ridges := 0, ridge_depth := 0.0) -> void:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var slopes := PackedVector2Array()
	var length := 0.0
	for i in outline.size() - 1:
		var step := outline[i + 1] - outline[i]
		slopes.append(Vector2(step.y, -step.x).normalized())
		length += step.length()
	var travelled := 0.0
	for i in slopes.size():
		var first := points.size()
		for end in 2:
			var slope := slopes[i]
			var other := i + (1 if end == 1 else -1)
			# Corners sharper than about 40 degrees stay crisp.
			if other >= 0 and other < slopes.size() and slope.dot(slopes[other]) > 0.76:
				slope = (slope + slopes[other]).normalized()
			var spot := outline[i + end]
			var v := (travelled + (outline[i + 1] - outline[i]).length() * end) / length
			for s in segments + 1:
				var angle := TAU * s / segments
				var out := Vector3(sin(angle), 0, cos(angle))
				var along := Vector3(cos(angle), 0, -sin(angle))
				var bulge := 1.0 + ridge_depth * cos(angle * ridges)
				var lean := -ridge_depth * ridges * sin(angle * ridges) / bulge
				points.append(out * spot.x * bulge + Vector3.UP * spot.y)
				normals.append(((out - along * lean) * slope.x + Vector3.UP * slope.y).normalized())
				uvs.append(Vector2(float(s) / segments, 1.0 - v))
		_grid(indices, first, 2, segments + 1)
		travelled += (outline[i + 1] - outline[i]).length()
	_add(points, normals, uvs, indices, material, _place(at, turn, stretch), true)


func add_mesh(mesh: PrimitiveMesh, material: Material, at: Vector3, turn := Vector3.ZERO, stretch := Vector3.ONE) -> void:
	var arrays := mesh.get_mesh_arrays()
	if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
		return
	_add(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_NORMAL], arrays[Mesh.ARRAY_TEX_UV], arrays[Mesh.ARRAY_INDEX], material, _place(at, turn, stretch), false)


## Rounds off an outline by running a smooth curve through its points.
static func smooth(outline: PackedVector2Array, steps := 6) -> PackedVector2Array:
	var result := PackedVector2Array()
	var last := outline.size() - 1
	for i in last:
		for s in steps:
			var spot := outline[i].cubic_interpolate(outline[i + 1], outline[maxi(i - 1, 0)], outline[mini(i + 2, last)], float(s) / steps)
			result.append(Vector2(maxf(spot.x, 0.0), spot.y))
	result.append(outline[last])
	return result


func _place(at: Vector3, turn: Vector3, stretch := Vector3.ONE) -> Transform3D:
	return Transform3D(Basis.from_euler(turn * PI / 180.0) * Basis.from_scale(stretch), at)


func _soft_stops(half: float, radius: float, steps: int) -> PackedFloat32Array:
	var stops := PackedFloat32Array()
	for i in steps + 1:
		stops.append(-half + radius * (1.0 - tan(PI / 4.0 * (1.0 - float(i) / steps))))
	for i in steps + 1:
		stops.append(-stops[steps - i])
	return stops


func _grid(indices: PackedInt32Array, first: int, rows: int, columns: int) -> void:
	for row in rows - 1:
		for column in columns - 1:
			var corner := first + row * columns + column
			indices.append_array([corner, corner + 1, corner + columns, corner + 1, corner + columns + 1, corner + columns])


func _add(points: PackedVector3Array, normals: PackedVector3Array, uvs: PackedVector2Array, indices: PackedInt32Array, material: Material, place: Transform3D, fix_facing: bool) -> void:
	if not _groups.has(material):
		_groups[material] = {"points": PackedVector3Array(), "normals": PackedVector3Array(), "uvs": PackedVector2Array(), "indices": PackedInt32Array()}
	var group: Dictionary = _groups[material]
	var first: int = group["points"].size()
	var tilt := place.basis.inverse().transposed()
	var turned := PackedVector3Array()
	for normal in normals:
		turned.append((tilt * normal).normalized())
	var shifted := PackedInt32Array()
	for i in range(0, indices.size(), 3):
		var a := indices[i]
		var b := indices[i + 1]
		var c := indices[i + 2]
		if fix_facing and (points[b] - points[a]).cross(points[c] - points[a]).dot(normals[a] + normals[b] + normals[c]) > 0.0:
			shifted.append_array([first + a, first + c, first + b])
		else:
			shifted.append_array([first + a, first + b, first + c])
	group["points"].append_array(place * points)
	group["normals"].append_array(turned)
	group["uvs"].append_array(uvs)
	group["indices"].append_array(shifted)
