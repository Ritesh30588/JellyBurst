extends Node
## Holds the state of the level the player is currently playing.

var current_level_id: int = 1
var mode: String = "classic"
var last_result: Dictionary = {}

func start_level(id: int, game_mode: String = "classic") -> void:
	current_level_id = id
	mode = game_mode

func finish(result: Dictionary) -> void:
	last_result = result

func clear_result() -> void:
	last_result = {}
