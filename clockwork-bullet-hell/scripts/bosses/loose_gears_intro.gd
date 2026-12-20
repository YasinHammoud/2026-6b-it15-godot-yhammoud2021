class_name LooseGearsIntro
## The Loose Gears' move in their entrance: joined like in the clock they came from, they
## turn, jam and burst apart to where they were placed.

const JOINED: Array[Vector2] = [Vector2(-40, 0), Vector2(16, 10), Vector2(50, -14)]


static func play(intro: BossIntro, gears: Array[LooseGear], sparks: AnimatedSprite2D) -> void:
	var rest: Array[Vector2] = []
	for i in gears.size():
		rest.append(gears[i].position)
	intro.tween.tween_callback(_place.bind(gears, JOINED))
	for i in 7:
		intro.sound(&"gear_click", -7.0 + i)
		intro.tween.tween_method(_turn.bind(gears), 0.0, 0.02 + 0.015 * i, 0.24 - 0.02 * i)
	intro.sound(&"shield_block")
	intro.tween.tween_callback(sparks.set_position.bind(JOINED[0] + Vector2(33, 6)))
	intro.tween.tween_callback(sparks.show)
	for i in 8:
		intro.tween.tween_callback(_shake.bind(gears, 1.0))
		intro.tween.tween_interval(0.05)
	intro.tween.tween_callback(_shake.bind(gears, 0.0))
	intro.tween.tween_callback(sparks.hide)
	intro.tween.tween_callback(sparks.set_position.bind(Vector2.ZERO))
	intro.sound(&"bench_hammer")
	intro.shake(&"ram_stun")
	intro.puff(Vector2(-10, 4))
	for i in gears.size():
		var move: Tween = intro.tween if i == 0 else intro.tween.parallel()
		move.tween_property(gears[i], ^"position", rest[i], 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro.tween.tween_interval(0.15)


static func _place(gears: Array[LooseGear], spots: Array[Vector2]) -> void:
	for i in gears.size():
		gears[i].position = spots[i]


## Neighbours turn against each other.
static func _turn(angle: float, gears: Array[LooseGear]) -> void:
	for i in gears.size():
		gears[i].spin((angle if i % 2 == 0 else -angle) * 34.0 / gears[i].radius)


static func _shake(gears: Array[LooseGear], strength: float) -> void:
	for gear in gears:
		gear.shake(strength)
