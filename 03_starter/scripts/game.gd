extends Node2D
# Windtrack game controller: gameplay loop, HUD, camera, track switching, ghost & best times.

const RunnerModel = preload("res://scripts/runner_model.gd")
const TrackLibrary = preload("res://scripts/track_library.gd")
const InputSetup = preload("res://scripts/input_setup.gd")
const GhostRecorder = preload("res://scripts/ghost_recorder.gd")

const BEST_PATH := "user://best_times.json"
const BG := Color("0b1026")
const PLATFORM := Color("2de2e6")
const PLATFORM_TOP := Color("9bf6ff")
const PLAYER_COL := Color("ffd166")
const COIN_COL := Color("f9c74f")
const GOAL_COL := Color("7bff00")

var track_index := 0
var tracks: Array = []
var track: Dictionary = {}
var model
var recorder
var best_times: Dictionary = {}
var world: Node2D
var player_rect: ColorRect
var ghost_rect: ColorRect
var coin_rects: Array = []
var camera: Camera2D
var hud_time: Label
var hud_coins: Label
var hud_state: Label
var hud_best: Label
var hud_msg: Label
var ghost_on := false
var ghost_samples: Array = []
var _finish_handled := false
var _shot_path := ""

func _ready() -> void:
	InputSetup.ensure_actions()
	_load_best()
	tracks = TrackLibrary.load_all()
	_build_hud()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_shot_path = a.substr(7)
	load_track(0)
	if _shot_path != "":
		_auto_take_shot()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	hud_time = Label.new()
	hud_time.position = Vector2(24, 16)
	layer.add_child(hud_time)
	hud_coins = Label.new()
	hud_coins.position = Vector2(24, 44)
	layer.add_child(hud_coins)
	hud_state = Label.new()
	hud_state.position = Vector2(24, 72)
	layer.add_child(hud_state)
	hud_best = Label.new()
	hud_best.position = Vector2(24, 100)
	layer.add_child(hud_best)
	hud_msg = Label.new()
	hud_msg.position = Vector2(24, 140)
	layer.add_child(hud_msg)

func load_track(i: int) -> void:
	if tracks.is_empty() or tracks.size() <= i:
		return
	track_index = i
	track = tracks[i]
	model = RunnerModel.new()
	model.setup(track)
	recorder = GhostRecorder.new()
	_finish_handled = false
	ghost_samples = []
	if world != null:
		world.queue_free()
	world = Node2D.new()
	world.name = "World"
	add_child(world)
	var bg := ColorRect.new()
	bg.color = BG
	bg.position = Vector2(-2000, -2000)
	bg.size = Vector2(20000, 6000)
	bg.z_index = -10
	world.add_child(bg)
	for p in track.get("platforms", []):
		var r := ColorRect.new()
		r.color = PLATFORM
		r.position = Vector2(float(p["x"]), float(p["y"]))
		r.size = Vector2(float(p["w"]), float(p["h"]))
		world.add_child(r)
	var gx := float(track.get("goal_x", 0.0))
	var goal := ColorRect.new()
	goal.color = GOAL_COL
	goal.position = Vector2(gx, 200)
	goal.size = Vector2(8, 160)
	world.add_child(goal)
	coin_rects = []
	for c in track.get("coins", []):
		var cr := ColorRect.new()
		cr.color = COIN_COL
		cr.size = Vector2(12, 12)
		cr.position = Vector2(float(c["x"]) - 6.0, float(c["y"]) - 6.0)
		world.add_child(cr)
		coin_rects.append(cr)
	player_rect = ColorRect.new()
	player_rect.color = PLAYER_COL
	world.add_child(player_rect)
	ghost_rect = ColorRect.new()
	ghost_rect.color = Color(1, 1, 1, 0.35)
	ghost_rect.visible = false
	world.add_child(ghost_rect)
	camera = Camera2D.new()
	world.add_child(camera)
	camera.make_current()
	hud_msg.text = "WINDTRACK   Wind: WASD/方向键   Space 跳(可二段)  Shift 冲刺  S 滑铲  R 重开  P 暂停  G 幽灵  1/2/3 赛道"
	_sync_view()

func _process(delta: float) -> void:
	if model == null:
		return
	if Input.is_action_just_pressed("restart"):
		load_track(track_index)
		return
	if Input.is_action_just_pressed("pause"):
		model.paused = not model.paused
	if Input.is_action_just_pressed("ghost"):
		ghost_on = not ghost_on
	for k in [1, 2, 3]:
		if Input.is_action_just_pressed("track_%d" % k):
			load_track(k - 1)
			return
	if model.paused:
		_sync_view()
		return
	var inp := {
		"move_left": Input.is_action_pressed("move_left"),
		"move_right": Input.is_action_pressed("move_right"),
		"jump": Input.is_action_just_pressed("jump"),
		"dash": Input.is_action_just_pressed("dash"),
		"slide": Input.is_action_just_pressed("slide"),
	}
	model.running = true
	model.step(delta, inp)
	recorder.push(model.race_time, model.x, model.y, model.state)
	if model.finished and not _finish_handled:
		_on_finish()
	_sync_view()

func _on_finish() -> void:
	_finish_handled = true
	ghost_samples = recorder.samples.duplicate(true)
	var id: String = str(track.get("id", "track"))
	var t: float = model.race_time
	var prev: float = float(best_times.get(id, -1.0))
	if prev < 0.0 or t < prev:
		best_times[id] = t
		_save_best()
	hud_msg.text = "FINISH  用时 %.2f 秒   金币 %d   (R 重开 / 1-3 换赛道)" % [t, model.coins_taken()]

func _ghost_sample_at(t: float) -> Dictionary:
	if ghost_samples.is_empty():
		return {}
	var best: Dictionary = ghost_samples[0]
	for s in ghost_samples:
		if absf(float(s["t"]) - t) < absf(float(best["t"]) - t):
			best = s
	return best

func _sync_view() -> void:
	if model == null or player_rect == null:
		return
	var h: float = model.body_height()
	player_rect.size = Vector2(RunnerModel.BODY_W, h)
	player_rect.position = Vector2(model.x - RunnerModel.BODY_W * 0.5, model.y - h)
	camera.position = Vector2(model.x, 360.0)
	var coins_arr: Array = model.coins
	for i in range(mini(coins_arr.size(), coin_rects.size())):
		coin_rects[i].visible = not coins_arr[i]["taken"]
	hud_time.text = "TIME  %.2f s" % model.race_time
	hud_coins.text = "COINS %d / %d" % [model.coins_taken(), model.coins.size()]
	hud_state.text = "STATE %s   dash_cd %.2f" % [model.state, model.dash_cd]
	var id: String = str(track.get("id", ""))
	if best_times.has(id):
		hud_best.text = "BEST  %.2f s   [%s · %s]" % [float(best_times[id]), str(track.get("name", "")), id]
	else:
		hud_best.text = "BEST  --   [%s · %s]" % [str(track.get("name", "")), id]
	if ghost_on and ghost_samples.size() > 0:
		var s: Dictionary = _ghost_sample_at(model.race_time)
		if s.size() > 0:
			ghost_rect.visible = true
			ghost_rect.size = Vector2(RunnerModel.BODY_W, RunnerModel.BODY_H)
			ghost_rect.position = Vector2(float(s["x"]) - 14.0, float(s["y"]) - 44.0)
	else:
		ghost_rect.visible = false

func _load_best() -> void:
	best_times = {}
	if not FileAccess.file_exists(BEST_PATH):
		return
	var f := FileAccess.open(BEST_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		best_times = parsed

func _save_best() -> void:
	var f := FileAccess.open(BEST_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(best_times))

func _auto_take_shot() -> void:
	# Advance a short scripted run so the screenshot shows gameplay, then save and quit.
	for i in 45:
		model.running = true
		model.step(1.0 / 60.0, {"move_right": true, "jump": i == 30})
	_sync_view()
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(_shot_path)
	get_tree().quit()

