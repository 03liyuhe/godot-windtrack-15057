extends RefCounted
# RunnerModel: pure deterministic kinematics for the Windtrack parkour runner.
# No engine nodes or physics server involved -> fully testable headless.

const GRAVITY := 1800.0
const JUMP_VELOCITY := -540.0
const DOUBLE_JUMP_VELOCITY := -460.0
const MOVE_ACCEL := 1800.0
const MOVE_MAX := 300.0
const FRICTION := 2200.0
const DASH_SPEED := 640.0
const DASH_DURATION := 0.18
const DASH_COOLDOWN := 1.2
const SLIDE_DURATION := 0.45
const BODY_W := 28.0
const BODY_H := 44.0
const SLIDE_H := 24.0
const COIN_RADIUS := 16.0
const FALL_LIMIT := 560.0

var x := 0.0
var y := 0.0
var vx := 0.0
var vy := 0.0
var on_floor := false
var jumps_left := 2
var dash_cd := 0.0
var dash_t := 0.0
var slide_t := 0.0
var facing := 1
var state := "idle"
var race_time := 0.0
var running := false
var finished := false
var paused := false
var platforms: Array = []
var goal_x := 0.0
var checkpoints: Array = []
var respawn_point := Vector2.ZERO
var coins: Array = []
var deaths := 0

func setup(track: Dictionary) -> void:
	platforms.clear()
	checkpoints.clear()
	coins.clear()
	for p in track.get("platforms", []):
		platforms.append(Rect2(float(p["x"]), float(p["y"]), float(p["w"]), float(p["h"])))
	for c in track.get("checkpoints", []):
		checkpoints.append({"pos": Vector2(float(c["x"]), float(c["y"])), "done": false})
	for c in track.get("coins", []):
		coins.append({"pos": Vector2(float(c["x"]), float(c["y"])), "taken": false})
	var st: Dictionary = track.get("start", {})
	x = float(st.get("x", 60.0))
	y = float(st.get("y", 360.0))
	goal_x = float(track.get("goal_x", 99999.0))
	vx = 0.0
	vy = 0.0
	on_floor = false
	jumps_left = 2
	dash_cd = 0.0
	dash_t = 0.0
	slide_t = 0.0
	facing = 1
	state = "idle"
	race_time = 0.0
	running = false
	finished = false
	paused = false
	deaths = 0
	respawn_point = Vector2(x, y)

func body_height() -> float:
	return SLIDE_H if slide_t > 0.0 else BODY_H

func body_rect() -> Rect2:
	var h := body_height()
	return Rect2(x - BODY_W * 0.5, y - h, BODY_W, h)

func _move_x(dx: float) -> void:
	if dx == 0.0:
		return
	x += dx
	var r := body_rect()
	for p in platforms:
		if r.intersects(p):
			if dx > 0.0:
				x = p.position.x - BODY_W * 0.5
			else:
				x = p.position.x + p.size.x + BODY_W * 0.5
			vx = 0.0
			r = body_rect()
			break

func _move_y(dy: float) -> void:
	y += dy
	on_floor = false
	var r := body_rect()
	for p in platforms:
		if r.intersects(p):
			if dy > 0.0:
				y = p.position.y
				vy = 0.0
				on_floor = true
			else:
				y = p.position.y + p.size.y + body_height()
				vy = 0.0
			r = body_rect()
			break

func respawn() -> void:
	x = respawn_point.x
	y = respawn_point.y
	vx = 0.0
	vy = 0.0
	on_floor = false
	jumps_left = 2
	dash_t = 0.0
	slide_t = 0.0
	vy = 0.0

func step(dt: float, inp: Dictionary) -> void:
	if paused or finished:
		return
	if running:
		race_time += dt
	var dir := 0.0
	if inp.get("move_left", false):
		dir -= 1.0
	if inp.get("move_right", false):
		dir += 1.0
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1

	if dash_cd > 0.0:
		dash_cd = maxf(0.0, dash_cd - dt)
	if slide_t > 0.0:
		slide_t = maxf(0.0, slide_t - dt)
	if dash_t > 0.0:
		dash_t = maxf(0.0, dash_t - dt)

	if inp.get("jump", false):
		if on_floor:
			vy = JUMP_VELOCITY
			on_floor = false
			jumps_left = 1
		elif jumps_left > 0:
			vy = DOUBLE_JUMP_VELOCITY
			jumps_left -= 1

	if inp.get("dash", false) and dash_cd <= 0.0 and dash_t <= 0.0:
		dash_t = DASH_DURATION
		dash_cd = DASH_COOLDOWN
		vy = 0.0
		vx = facing * DASH_SPEED

	if inp.get("slide", false) and on_floor and slide_t <= 0.0:
		slide_t = SLIDE_DURATION

	if dash_t > 0.0:
		vx = facing * DASH_SPEED
		vy = 0.0
	else:
		if dir != 0.0:
			vx = clampf(vx + dir * MOVE_ACCEL * dt, -MOVE_MAX, MOVE_MAX)
		else:
			if absf(vx) <= FRICTION * dt:
				vx = 0.0
			else:
				vx -= signf(vx) * FRICTION * dt
		vy += GRAVITY * dt

	_move_x(vx * dt)
	_move_y(vy * dt)

	if on_floor:
		jumps_left = 2

	# coins
	var r := body_rect()
	for c in coins:
		if not c["taken"] and r.grow(COIN_RADIUS).has_point(c["pos"]):
			c["taken"] = true

	# checkpoints (activated when the runner's x reaches them)
	for cp in checkpoints:
		if not cp["done"] and x >= cp["pos"].x:
			cp["done"] = true
			respawn_point = cp["pos"]

	# fell off the track -> respawn
	if y > FALL_LIMIT:
		deaths += 1
		respawn()

	if x >= goal_x:
		finished = true
		running = false

	if finished:
		state = "finish"
	elif dash_t > 0.0:
		state = "dash"
	elif not on_floor:
		state = "jump"
	elif slide_t > 0.0:
		state = "slide"
	elif absf(vx) > 5.0:
		state = "run"
	else:
		state = "idle"

func coins_taken() -> int:
	var n := 0
	for c in coins:
		if c["taken"]:
			n += 1
	return n

