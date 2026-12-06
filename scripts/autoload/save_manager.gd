extends Node
## Persistent save manager. Everything the player earns lives here.

const SAVE_PATH := "user://save.json"

var data: Dictionary = {}

func _ready() -> void:
	load_game()
	refresh_lives()

func default_data() -> Dictionary:
	return {
		"coins": 150,
		"lives": 5,
		"max_lives": 5,
		"life_regen_seconds": 1200,
		"last_life_ts": int(Time.get_unix_time_from_system()),
		"unlocked_level": 1,
		"levels": {},
		"boosters": {
			"hammer": 1,
			"hand": 1,
			"shuffle": 1,
			"blast": 1,
			"extra_moves": 1,
			"color_cleaner": 1,
			"row": 1,
			"col": 1,
			"rainbow": 1
		},
		"achievements": {},
		"settings": {"sound": true, "music": true, "quality": 1},
		"daily": {"last_claim": 0, "streak": 0},
		"ads_removed": false,
		"total_score": 0
	}

func load_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f != null:
			var text := f.get_as_text()
			f.close()
			var parsed = JSON.parse_string(text)
			if typeof(parsed) == TYPE_DICTIONARY:
				data = _merge_defaults(default_data(), parsed)
				return
	data = default_data()

func _merge_defaults(base: Dictionary, saved: Dictionary) -> Dictionary:
	var result := base.duplicate(true)
	for k in saved.keys():
		if result.has(k) and typeof(result[k]) == TYPE_DICTIONARY and typeof(saved[k]) == TYPE_DICTIONARY:
			result[k] = _merge_defaults(result[k], saved[k])
		else:
			result[k] = saved[k]
	return result

func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()

func reset_progress() -> void:
	data = default_data()
	save_game()

# --- lives -------------------------------------------------------------
func refresh_lives() -> void:
	var now := int(Time.get_unix_time_from_system())
	var last: int = int(data.get("last_life_ts", now))
	var regen: int = int(data.get("life_regen_seconds", 1200))
	var max_lives: int = int(data.get("max_lives", 5))
	var lives: int = int(data.get("lives", max_lives))
	if lives >= max_lives:
		data["last_life_ts"] = now
		return
	var elapsed := now - last
	var gained := elapsed / regen
	if gained > 0:
		lives = mini(max_lives, lives + int(gained))
		data["lives"] = lives
		data["last_life_ts"] = last + int(gained) * regen
		if lives >= max_lives:
			data["last_life_ts"] = now
		save_game()

func seconds_to_next_life() -> int:
	var max_lives: int = int(data.get("max_lives", 5))
	if int(data.get("lives", 0)) >= max_lives:
		return 0
	var regen: int = int(data.get("life_regen_seconds", 1200))
	var now := int(Time.get_unix_time_from_system())
	var last: int = int(data.get("last_life_ts", now))
	return maxi(0, regen - (now - last))

func spend_life() -> bool:
	if int(data.get("lives", 0)) <= 0:
		return false
	data["lives"] = int(data["lives"]) - 1
	if int(data.get("lives", 0)) == int(data.get("max_lives", 5)) - 1:
		data["last_life_ts"] = int(Time.get_unix_time_from_system())
	save_game()
	return true

func add_lives(n: int) -> void:
	data["lives"] = mini(int(data.get("max_lives", 5)), int(data.get("lives", 0)) + n)
	save_game()

# --- coins -------------------------------------------------------------
func add_coins(n: int) -> void:
	data["coins"] = maxi(0, int(data.get("coins", 0)) + n)
	save_game()

func spend_coins(n: int) -> bool:
	if int(data.get("coins", 0)) < n:
		return false
	data["coins"] = int(data["coins"]) - n
	save_game()
	return true

# --- levels ------------------------------------------------------------
func level_info(id: int) -> Dictionary:
	return data.get("levels", {}).get(str(id), {})

func is_level_unlocked(id: int) -> bool:
	return id <= int(data.get("unlocked_level", 1))

func complete_level(id: int, stars: int, score: int, coins: int) -> void:
	var key := str(id)
	var levels: Dictionary = data["levels"]
	var prev: Dictionary = levels.get(key, {})
	var best_score: int = maxi(int(prev.get("high_score", 0)), score)
	var best_stars: int = maxi(int(prev.get("stars", 0)), stars)
	levels[key] = {"stars": best_stars, "high_score": best_score, "completed": true}
	data["levels"] = levels
	if id + 1 > int(data.get("unlocked_level", 1)):
		data["unlocked_level"] = id + 1
	data["total_score"] = int(data.get("total_score", 0)) + score
	add_coins(coins)
	save_game()

func total_stars() -> int:
	var total := 0
	for k in data.get("levels", {}).keys():
		total += int(data["levels"][k].get("stars", 0))
	return total

# --- boosters ----------------------------------------------------------
func booster_count(name: String) -> int:
	return int(data.get("boosters", {}).get(name, 0))

func add_booster(name: String, n: int = 1) -> void:
	var b: Dictionary = data["boosters"]
	b[name] = int(b.get(name, 0)) + n
	data["boosters"] = b
	save_game()

func use_booster(name: String) -> bool:
	var b: Dictionary = data["boosters"]
	if int(b.get(name, 0)) <= 0:
		return false
	b[name] = int(b[name]) - 1
	data["boosters"] = b
	save_game()
	return true

# --- settings ----------------------------------------------------------
func setting(key: String, fallback = true):
	return data.get("settings", {}).get(key, fallback)

func set_setting(key: String, value) -> void:
	var s: Dictionary = data["settings"]
	s[key] = value
	data["settings"] = s
	save_game()

# --- daily -------------------------------------------------------------
func can_claim_daily() -> bool:
	var last: int = int(data.get("daily", {}).get("last_claim", 0))
	var now := int(Time.get_unix_time_from_system())
	return now - last >= 86400

func claim_daily() -> Dictionary:
	var d: Dictionary = data["daily"]
	var now := int(Time.get_unix_time_from_system())
	var last: int = int(d.get("last_claim", 0))
	if now - last >= 86400:
		if now - last < 172800:
			d["streak"] = int(d.get("streak", 0)) + 1
		else:
			d["streak"] = 1
	else:
		d["streak"] = int(d.get("streak", 0))
	d["last_claim"] = now
	data["daily"] = d
	var reward := 50 + int(d.get("streak", 1)) * 25
	add_coins(reward)
	save_game()
	return {"coins": reward, "streak": int(d.get("streak", 1))}
