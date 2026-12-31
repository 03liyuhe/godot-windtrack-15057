extends RefCounted
# GhostRecorder: samples (t, x, y, state) at a fixed interval for ghost replay.

var interval := 0.1
var samples: Array = []
var _last_t := -999.0

func reset() -> void:
	samples.clear()
	_last_t = -999.0

func push(t: float, x: float, y: float, st: String) -> void:
	if t - _last_t >= interval - 0.0001:
		samples.append({"t": t, "x": x, "y": y, "state": st})
		_last_t = t

func at(t: float) -> Dictionary:
	if samples.is_empty():
		return {}
	var best: Dictionary = samples[0]
	for s in samples:
		if absf(float(s["t"]) - t) < absf(float(best["t"]) - t):
			best = s
	return best

