extends RefCounted
# Windtrack starter skeleton.
# TODO: implement the mechanics described in 01_request/README_zh.md (US-01..US-14).
# tests/run_tests.gd describes the exact expected behaviour; on this skeleton most checks FAIL.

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
	# TODO: read platforms / coins / checkpoints / start / goal_x / par_time from track
	pass

func body_height() -> float:
	return BODY_H

func body_rect() -> Rect2:
	return Rect2(x - BODY_W * 0.5, y - BODY_H, BODY_W, BODY_H)

func respawn() -> void:
	# TODO: put the runner back on respawn_point and clear velocities
	pass

func step(dt: float, inp: Dictionary) -> void:
	# TODO: timer; run accel/friction; jump + double jump; dash + 1.2s cooldown;
	# slide + body height; platform collisions; coins; checkpoints; fall respawn; goal; states
	pass

func coins_taken() -> int:
	return 0
