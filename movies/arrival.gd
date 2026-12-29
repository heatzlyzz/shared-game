class_name Arrival
extends RefCounted
## The first evening in Soggy Bottom: the sea, the truck coming in backwards, and a theft in broad moonlight.
## Everybody watches their own, so nobody waits for anybody.


static func play(street: StreetSet, player: Player, sounds: SoundBox) -> void:
	var movie := Movie.new()
	street.add_child(movie)
	var life: Node3D = street.get_node("HarborLife")
	var truck := street.truck
	var home := truck.position
	var far := home + Vector3(-3.2, 0, 27.0)
	player.can_act = false
	player.hide()
	movie.begin()
	movie.fade(true, 0.0)
	truck.position = far
	movie.fade(false, 0.7)
	movie.say("Soggy Bottom. Population: 3. Gulls: all of them.", 3.2)
	sounds.play("whistle", -14.0)
	await movie.shoot(3.8, Vector3(-6.7, 0.7, -12.2), Vector3(-6.3, 2.3, -13.6), Vector3(-19, 5.0, -46), Vector3(-15, 9.0, -46), 48, 42)
	movie.say("We came the usual way. Backwards.", 2.8)
	sounds.play("truck_start", -8.0)
	var state := {"at": far, "honked": false}
	var drive := func(part: float):
		var smooth := 1.0 - pow(1.0 - part, 2.0)
		var at := far.lerp(home, smooth)
		at.x = lerpf(far.x, home.x, smoothstep(0.45, 1.0, smooth))
		truck.roll(at.z - state["at"].z)
		truck.position = at
		truck.rotation.y = 0.16 * sin(smoothstep(0.4, 1.0, smooth) * PI)
		state["at"] = at
		if part > 0.8 and not state["honked"]:
			state["honked"] = true
			sounds.play("honk", -8.0)
	await movie.shoot(4.0, Vector3(-1.6, 0.9, 12.4), Vector3(-0.9, 1.7, 11.6), Vector3(1.6, 2.0, 32), Vector3(4.4, 1.5, 17), 48, 44, drive)
	truck.position = home
	truck.rotation.y = 0.0
	movie.say("Nobody steals here. Nobody human.", 3.4, UiLook.SUN)
	# The gull is on its way to the captain's hair.
	life.start_theft()
	await movie.shoot(3.9, Vector3(-3.6, 3.0, 14.4), Vector3(-3.0, 3.2, 14.0), Vector3(-5.3, 3.1, 12.0), Vector3(-4.2, 3.9, 10.6), 40, 46)
	movie.say("Three homes. One floats, one fries, one used to dive.", 3.8)
	await movie.shoot(4.2, Vector3(0.6, 9.4, 15.0), Vector3(0.0, 4.4, 3.4), Vector3(-1.5, 1.5, -6), Vector3(0.5, 2.2, -16), 52, 46)
	if not movie.is_skipped:
		await movie.fade(true, 0.3)
	truck.position = home
	truck.rotation.y = 0.0
	player.show()
	player.can_act = true
	movie.end()
	movie.queue_free()
