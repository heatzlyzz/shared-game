class_name CameraSpots
extends RefCounted
## Finds a security camera that really saw it: the one of that room, a corner under the ceiling, or a post in the garden.
## A place only counts when nothing stands between it and what happened, so it never looks through a wall.

const HEAD := 1.25
## What matters: seconds from the moment, and how much.
const LOOKS := [[-1.6, 1.0], [-1.0, 1.5], [-0.5, 2.0], [0.0, 5.0], [0.5, 2.0], [1.2, 1.0]]
const LEAST := 0.55
const CORNER := 0.32
const HANGS := 2.42
const TOO_NEAR := 1.9
const BEST_FAR := 5.5
const MOST_FAR := 9.5
const BODY := 0.14
## A face is funnier than a back.
const FACE := 0.35
## Nobody's head may be in front of a flying cactus: this many radians apart.
const APART := 0.17
## Lamps and plants cannot be bumped into, but they do hang in front of faces.
const CLUTTER := 1.5
## The truck from above, as steps from Yard.TRUCK_AT, and its own cameras.
const TRUCK := Rect2(-1.4, -3.4, 2.8, 6.6)
const IN_TRUCK := [Vector3(0.9, 2.3, 0.9), Vector3(-0.9, 2.3, 0.9), Vector3(0.9, 2.3, -2.9), Vector3(-0.9, 2.3, -2.9)]


## {from, to, name} or {} when no camera saw it.
static func find(tape: NightTape, moment: Dictionary) -> Dictionary:
	var job := tape.job
	var points := _points(tape, moment)
	var middle := Vector3.ZERO
	var weight := 0.0
	for point: Array in points:
		middle += point[0] * point[1]
		weight += point[1]
	middle /= weight
	var star: Dictionary = tape.read(moment["at"])["crew"].get(moment["who"], {})
	var forward: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, star["turn"]) if not star.is_empty() else Vector3.ZERO
	var space := job.get_world_3d().direct_space_state
	var skip := _people(job)
	var thing: Vector3 = moment["place"] if moment["item"] >= 0 else Vector3.INF
	var owner_: Dictionary = tape.read(moment["at"])["owner"]
	var is_up: bool = owner_["state"] in [Homeowner.State.SEARCHING, Homeowner.State.LEAVING, Homeowner.State.SLEEPWALKING, Homeowner.State.CHASING, Homeowner.State.ANSWERING, Homeowner.State.ON_PHONE]
	var clutter := _clutter(job, middle)
	var best := {}
	var most := -INF
	for place: Array in _places(job, middle, moment["place"]):
		var from: Vector3 = place[0]
		var far := from.distance_to(middle)
		if far > MOST_FAR or not _is_free(space, from, skip):
			continue
		var seen := 0.0
		var sees_it := false
		for point: Array in points:
			var query := PhysicsRayQueryParameters3D.create(from, point[0], 0xffffffff, skip)
			query.hit_from_inside = true
			if space.intersect_ray(query).is_empty():
				seen += point[1]
				sees_it = sees_it or point[2]
		var share := seen / weight
		if not sees_it or share < LEAST:
			continue
		var worth: float = share + place[2] - 0.05 * absf(far - BEST_FAR) - (0.5 if far < TOO_NEAR else 0.0)
		var goals: Array[Vector3] = [middle]
		if not star.is_empty():
			goals.append(star["place"] + Vector3.UP * HEAD)
		if thing.is_finite():
			goals.append(thing + Vector3.UP * 0.1)
		for goal in goals:
			if clutter.any(func(box: AABB): return not box.has_point(goal) and box.intersects_segment(from, goal)):
				worth -= 0.3
		if thing.is_finite() and not star.is_empty() and (thing - from).angle_to(star["place"] + Vector3.UP * 0.9 - from) < APART:
			worth -= 0.6
		if thing.is_finite():
			# Not straight down on it, and the thrower in the same picture.
			worth -= 0.5 * float(thing.distance_to(from) < 2.8) + 0.3 * float((thing - from).angle_to(middle - from) > 0.45)
		if is_up and not star.is_empty() and moment["kind"] != "sleepwalker":
			var body: Vector3 = owner_["place"] + Vector3.UP - from
			var behind: Vector3 = star["place"] + Vector3.UP - from
			if body.length() < behind.length() + 0.1 and body.angle_to(behind) < 0.45:
				worth -= 0.7
		worth += FACE * (0.4 if thing.is_finite() else 1.0) * forward.dot(((from - middle) * Vector3(1, 0, 1)).normalized())
		if worth > most:
			most = worth
			best = {"from": from, "to": middle, "name": place[1]}
	return best


## [where, how much it matters, whether it has to be seen]
static func _points(tape: NightTape, moment: Dictionary) -> Array:
	var points := []
	if moment["kind"] == "wake":
		return [[moment["place"], 1.0, true]]
	for look: Array in LOOKS:
		var crew: Dictionary = tape.read(minf(moment["at"] + look[0], tape.clock))["crew"]
		if crew.has(moment["who"]):
			var low := 0.55 if crew[moment["who"]]["flags"] & NightTape.SNEAKS else HEAD
			points.append([crew[moment["who"]]["place"] + Vector3.UP * low, look[1], look[0] == 0.0 and moment["kind"] != "close"])
	if moment["item"] >= 0:
		points.append([tape.read(moment["at"] - 0.3)["items"][moment["item"]].origin, 2.0, false])
	points.append([moment["place"] + Vector3.UP * (0.15 if moment["item"] >= 0 else 0.5), 2.0, points.is_empty() or moment["kind"] == "close" or moment["item"] >= 0])
	return points


## [place, name, bonus] of everything a camera could hang on.
static func _places(job: Job, near: Vector3, moment_at: Vector3) -> Array:
	var places := []
	var plan: Dictionary = HousePlan.of(job.house_id)["rooms"]
	var rooms := job.house.get_node("Rooms")
	for id: String in plan:
		var area: Rect2 = plan[id][0]
		var floor_y: float = plan[id][1] * HousePlan.UPSTAIRS
		if not rooms.has_node(id) or absf(floor_y + 1.2 - near.y) > 3.6 or not area.grow(4.0).has_point(Vector2(near.x, near.z)):
			continue
		var number := rooms.get_node(id).get_index() + 1
		var is_there: bool = HousePlan.room_at(job.house_id, moment_at) == id
		var extra := 0.2 if is_there else 0.0
		var called := "CAM %02d  %s" % [number, id.capitalize().to_upper()]
		places.append([rooms.get_node(id).get_node("PhotoCamera").global_position, called, extra + 0.12])
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0.5, 0), Vector2(0.5, 1), Vector2(0, 0.5), Vector2(1, 0.5)]:
			var at := area.grow(-CORNER).position + area.grow(-CORNER).size * corner
			for high: float in [HANGS, HANGS - 0.45]:
				places.append([Vector3(at.x, floor_y + high, at.y), called, extra])
	# Only rooms have walls that stop a look everywhere, so what happens upstairs is never seen from the garden.
	if near.y > HousePlan.UPSTAIRS - 0.4 or HousePlan.is_indoors(job.house_id, near) or HousePlan.is_indoors(job.house_id, moment_at):
		return places
	var is_truck := _in_truck(near)
	var outside := "CAM 00  GARDEN"
	if is_truck:
		for step: Vector3 in IN_TRUCK:
			places.append([Yard.TRUCK_AT + step, "CAM 00  TRUCK", 0.2])
	for far: float in [3.2, 4.4, 5.6, 7.0]:
		for i in 16:
			var at := near + Vector3.BACK.rotated(Vector3.UP, TAU * i / 16.0) * far
			at.y = 2.75
			if not _in_truck(at) and not HousePlan.is_indoors(job.house_id, at) and not HousePlan.is_indoors(job.house_id, Vector3(at.x, 3.2, at.z)):
				places.append([at, outside, 0.0])
	return places


## The space that small things near this place take up.
static func _clutter(job: Job, near: Vector3) -> Array[AABB]:
	var found: Array[AABB] = []
	for mesh: MeshInstance3D in job.house.get_node("Rooms").find_children("*", "MeshInstance3D", true, false):
		if not mesh.is_visible_in_tree() or mesh.mesh == null:
			continue
		var box := mesh.global_transform * mesh.get_aabb()
		if box.get_longest_axis_size() < CLUTTER and box.size.y > 0.1 and box.get_center().distance_to(near) < MOST_FAR:
			found.append(box.grow(0.04))
	return found


static func _in_truck(at: Vector3) -> bool:
	return TRUCK.has_point(Vector2(at.x - Yard.TRUCK_AT.x, at.z - Yard.TRUCK_AT.z))


static func _is_free(space: PhysicsDirectSpaceState3D, at: Vector3, skip: Array[RID]) -> bool:
	var ball := SphereShape3D.new()
	ball.radius = BODY
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.transform.origin = at
	query.exclude = skip
	return space.intersect_shape(query, 1).is_empty()


## People and stolen things move, so they are never in the way.
static func _people(job: Job) -> Array[RID]:
	var skip: Array[RID] = []
	for body: Node in [job.player, job.extras.homeowner, job.extras.dog] + job.crew.everyone() + job.items:
		if body is CollisionObject3D:
			skip.append(body.get_rid())
	return skip
