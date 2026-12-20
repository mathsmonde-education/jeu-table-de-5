class_name ScoreManager
## Sauvegarde des scores avec pseudonyme (user://, persiste aussi sur le web).

const SAVE_PATH := "user://scores.json"
const MAX_SCORES := 10


static func load_data() -> Dictionary:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		var data = JSON.parse_string(f.get_as_text())
		if data is Dictionary and data.has("scores"):
			return data
	return {"scores": [], "pseudo": ""}


static func last_pseudo() -> String:
	return str(load_data().get("pseudo", ""))


static func best_scores() -> Array:
	return load_data().get("scores", [])


static func save_score(pseudo: String, score: int, difficulty: String) -> void:
	var data := load_data()
	var name := pseudo.strip_edges()
	if name.is_empty():
		name = "Pilote"
	data["pseudo"] = name
	var scores: Array = data.get("scores", [])
	scores.append({
		"pseudo": name,
		"score": score,
		"diff": difficulty,
		"date": Time.get_date_string_from_system(),
	})
	scores.sort_custom(func(a, b): return a["score"] > b["score"])
	while scores.size() > MAX_SCORES:
		scores.pop_back()
	data["scores"] = scores
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
