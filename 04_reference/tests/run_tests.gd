extends SceneTree
# Windtrack reference test suite: 18 headless assertions.
# Run:  godot --headless --path <project> --script res://tests/run_tests.gd

var passed := 0
var failed := 0
const DT := 1.0 / 60.0

func check(name: String, cond: bool, detail: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  " + name + (("  " + detail) if detail != "" else ""))
	else:
		failed += 1
		print("FAIL  " + name + (("  " + detail) if detail != "" else ""))

func _autopilot(m, dt: float) -> Dictionary:
	var inp := {"move_right": true}
	if m.on_floor:
		var ahead_ok := false
		for p in m.platforms:
			if p.position.y <= m.y + 2.0 and p.position.y + p.size.y >= m.y - 2.0:
				if p.position.x <= m.x + 46.0 and p.position.x + p.size.x >= m.x + 16.0:
					ahead_ok = true
					break
		if not ahead_ok:
			inp["jump"] = true
	return inp

func _full_run(M, track) -> Dictionary:
	var m = M.new()
	m.setup(track)
	m.running = true
	var guard := 0
	while not m.finished and guard < 4000:
		var inp := _autopilot(m, DT)
		m.step(DT, inp)
		guard += 1
	return {"finished": m.finished, "time": m.race_time, "x": m.x, "coins": m.coins_taken(), "deaths": m.deaths, "steps": guard}

func _initialize() -> void:
	var M = load("res://scripts/runner_model.gd")
	var L = load("res://scripts/track_library.gd")
	var I = load("res://scripts/input_setup.gd")
	var G = load("res://scripts/ghost_recorder.gd")

	var tracks: Array = L.load_all()
	var errs: Array = []
	for t in tracks:
		errs.append_array(L.validate(t))
	check("01_tracks_load", tracks.size() == 3 and errs.is_empty(), "tracks=%d errors=%s" % [tracks.size(), str(errs)])
	var t1: Dictionary = tracks[0] if tracks.size() > 0 else {}

	# 02 initial landing
	var m = M.new()
	if not t1.is_empty():
		m.setup(t1)
	for i in 60:
		m.step(DT, {})
	check("02_initial_landing", m.on_floor and absf(m.y - 360.0) < 0.01, "y=%.3f on_floor=%s" % [m.y, str(m.on_floor)])

	# 03 jump height vs v^2/(2g)
	var m3 = M.new(); m3.setup(t1)
	for i in 5: m3.step(DT, {})
	var base_y: float = m3.y
	m3.step(DT, {"jump": true})
	var min_y: float = m3.y
	for i in 60:
		m3.step(DT, {})
		if m3.y < min_y: min_y = m3.y
	var h: float = base_y - min_y
	var expected: float = 540.0 * 540.0 / (2.0 * 1800.0)
	var rel: float = absf(h - expected) / expected
	check("03_jump_height_formula", rel <= 0.06, "height=%.2f expected=%.2f rel=%.3f" % [h, expected, rel])

	# 04 double jump only once
	var m4 = M.new(); m4.setup(t1)
	for i in 5: m4.step(DT, {})
	m4.step(DT, {"jump": true})           # ground jump
	for i in 5: m4.step(DT, {})
	m4.step(DT, {"jump": true})           # air jump (double)
	var vy_after_double: float = m4.vy
	var jumps_after: int = m4.jumps_left
	m4.step(DT, {"jump": true})           # third press must do nothing
	var vy_after_third: float = m4.vy
	var third_blocked: bool = vy_after_third > vy_after_double   # gravity keeps pulling down
	check("04_double_jump_once", jumps_after == 0 and third_blocked, "jumps_left=%d vy2=%.1f vy3=%.1f" % [jumps_after, vy_after_double, vy_after_third])

	# 05 dash cooldown 1.2s
	var m5 = M.new(); m5.setup(t1)
	for i in 5: m5.step(DT, {})
	m5.step(DT, {"dash": true})
	var dash_started: bool = m5.dash_t > 0.0
	var cd_after: float = m5.dash_cd
	for i in 30: m5.step(DT, {})          # 0.5 s
	m5.step(DT, {"dash": true})           # still cooling down
	var blocked = m5.dash_t <= 0.0
	for i in 50: m5.step(DT, {})          # beyond 1.2 s total
	m5.step(DT, {"dash": true})
	var again: bool = m5.dash_t > 0.0
	check("05_dash_cooldown", dash_started and absf(cd_after - 1.2) < 0.01 and blocked and again,
		"started=%s cd=%.2f blocked=%s again=%s" % [str(dash_started), cd_after, str(blocked), str(again)])

	# 06 no penetration during a scripted run
	var m6 = M.new(); m6.setup(t1)
	m6.running = true
	var overlaps := 0
	var g6 := 0
	while not m6.finished and g6 < 4000:
		m6.step(DT, _autopilot(m6, DT))
		var r: Rect2 = m6.body_rect()
		for p in m6.platforms:
			if r.intersects(p):
				overlaps += 1
		g6 += 1
	check("06_no_penetration", m6.finished and overlaps == 0, "finished=%s overlaps=%d steps=%d" % [str(m6.finished), overlaps, g6])

	# 07 checkpoint + respawn
	var m7 = M.new(); m7.setup(t1)
	m7.x = 905.0
	m7.step(DT, {})
	var rp: Vector2 = m7.respawn_point
	m7.respawn()
	check("07_checkpoint_respawn", absf(rp.x - 900.0) < 0.01 and absf(m7.x - 900.0) < 0.01 and absf(m7.y - 360.0) < 0.01,
		"respawn_point=(%.1f,%.1f) after_respawn=(%.1f,%.1f)" % [rp.x, rp.y, m7.x, m7.y])

	# 08 timer equals accumulated dt
	var m8 = M.new(); m8.setup(t1)
	m8.running = true
	for i in 120: m8.step(DT, {})
	check("08_timer_accumulates", absf(m8.race_time - 2.0) < 0.001, "race_time=%.4f" % m8.race_time)

	# 09 coins collected
	var m9 = M.new(); m9.setup(t1)
	var first_coin: Dictionary = m9.coins[0] if m9.coins.size() > 0 else {}
	if not first_coin.is_empty():
		m9.x = first_coin["pos"].x
	m9.step(DT, {})
	check("09_coin_count", m9.coins_taken() == 1, "coins_taken=%d" % m9.coins_taken())

	# 10 state machine
	var m10 = M.new(); m10.setup(t1)
	for i in 5: m10.step(DT, {})
	var s_idle: String = m10.state
	for i in 20: m10.step(DT, {"move_right": true})
	var s_run: String = m10.state
	m10.step(DT, {"jump": true})
	var s_jump: String = m10.state
	for i in 90: m10.step(DT, {})
	m10.step(DT, {"slide": true})
	var s_slide: String = m10.state
	check("10_state_machine", s_idle == "idle" and s_run == "run" and s_jump == "jump" and s_slide == "slide",
		"idle=%s run=%s jump=%s slide=%s" % [s_idle, s_run, s_jump, s_slide])

	# 11 deterministic scripted run (twice -> identical)
	var a: Dictionary = _full_run(M, t1)
	var b: Dictionary = _full_run(M, t1)
	check("11_deterministic_run", a["finished"] and b["finished"] and absf(float(a["time"]) - float(b["time"])) < 0.000001,
		"t1=%.4f t2=%.4f" % [float(a["time"]), float(b["time"])])

	# 12 pause stops the timer
	var m12 = M.new(); m12.setup(t1)
	m12.running = true
	for i in 10: m12.step(DT, {})
	var t_before: float = m12.race_time
	m12.paused = true
	for i in 60: m12.step(DT, {"move_right": true})
	check("12_pause_stops_timer", absf(m12.race_time - t_before) < 0.0001, "before=%.4f after=%.4f" % [t_before, m12.race_time])

	# 13 slide changes body height
	var m13 = M.new(); m13.setup(t1)
	for i in 5: m13.step(DT, {})
	var h_norm: float = m13.body_height()
	m13.step(DT, {"slide": true})
	var h_slide: float = m13.body_height()
	check("13_slide_height", h_norm == 44.0 and h_slide == 24.0, "normal=%.1f slide=%.1f" % [h_norm, h_slide])

	# 14 ghost recorder replay
	var g = G.new()
	for i in 40:
		g.push(i * 0.05, 100.0 + i * 5.0, 300.0, "run")
	var s5: Dictionary = g.samples[5]
	var got: Dictionary = g.at(float(s5["t"]))
	check("14_ghost_replay", g.samples.size() >= 15 and absf(float(got["x"]) - float(s5["x"])) < 0.01,
		"samples=%d t=%.2f x=%.1f" % [g.samples.size(), float(s5["t"]), float(got["x"])])

	# 15 best time persistence
	var path := "user://best_times_test.json"
	var wf := FileAccess.open(path, FileAccess.WRITE)
	wf.store_string(JSON.stringify({"track_1": 12.34}))
	wf.close()
	var rf := FileAccess.open(path, FileAccess.READ)
	var parsed = JSON.parse_string(rf.get_as_text())
	rf.close()
	check("15_best_time_persist", typeof(parsed) == TYPE_DICTIONARY and absf(float(parsed.get("track_1", 0.0)) - 12.34) < 0.001,
		"readback=%s" % str(parsed.get("track_1", "none")))

	# 16 input actions registered
	I.ensure_actions()
	var all_ok := true
	for act in I.ACTIONS:
		if not InputMap.has_action(act):
			all_ok = false
	check("16_input_actions", all_ok and InputMap.action_get_events("jump").size() > 0, "actions=%d" % I.ACTIONS.size())

	# 17 goal finish (scripted run reaches goal_x)
	check("17_goal_finish", a["finished"] and float(a["x"]) >= float(t1.get("goal_x", 99999.0)),
		"finished=%s x=%.1f goal=%.1f time=%.3f" % [str(a["finished"]), float(a["x"]), float(t1.get("goal_x", 0.0)), float(a["time"])])

	# 18 coins collected during the scripted run
	check("18_autopilot_coins", int(a["coins"]) >= 10 and int(a["deaths"]) == 0,
		"coins=%d deaths=%d" % [int(a["coins"]), int(a["deaths"])])

	print("RESULT: %d PASS / %d FAIL" % [passed, failed])
	quit(0 if failed == 0 else 1)

