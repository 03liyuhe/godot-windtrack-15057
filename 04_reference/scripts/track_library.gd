extends RefCounted
# TrackLibrary: loads the 3 JSON track definitions that ship with the project.

const TRACK_PATHS := [
	"res://data/tracks/track_1.json",
	"res://data/tracks/track_2.json",
	"res://data/tracks/track_3.json",
]
const REQUIRED_KEYS := ["id", "name", "start", "goal_x", "par_time", "platforms"]

static func load_track(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed

static func load_all() -> Array:
	var out: Array = []
	for p in TRACK_PATHS:
		out.append(load_track(p))
	return out

static func validate(track: Dictionary) -> Array:
	var errs: Array = []
	for k in REQUIRED_KEYS:
		if not track.has(k):
			errs.append("missing key: " + k)
	if track.get("platforms", []).size() == 0:
		errs.append("no platforms")
	if float(track.get("goal_x", 0.0)) <= float(track.get("start", {}).get("x", 0.0)):
		errs.append("goal_x must be after start.x")
	if float(track.get("par_time", 0.0)) <= 0.0:
		errs.append("par_time must be positive")
	return errs

