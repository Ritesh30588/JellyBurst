extends Node
## Lightweight audio manager. Gracefully handles missing audio assets.

const SFX_DIR := "res://assets/audio/"
const SFX_NAMES := [
	"swap", "match", "combo", "explosion", "lightning", "fire",
	"click", "star", "win", "lose", "blocker", "bomb"
]
const MUSIC_NAME := "music"

var _sfx_cache: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _next := 0
var _sfx_count := 8

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in _sfx_count:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Master"
	_music.volume_db = -8.0
	add_child(_music)
	_load_all()

func _load_all() -> void:
	for sfx_name in SFX_NAMES:
		var path: String = SFX_DIR + str(sfx_name) + ".wav"
		if FileAccess.file_exists(path):
			var stream = load(path)
			if stream != null:
				_sfx_cache[sfx_name] = stream
	var mpath: String = SFX_DIR + MUSIC_NAME + ".wav"
	if FileAccess.file_exists(mpath):
		var mstream = load(mpath)
		if mstream is AudioStreamWAV:
			mstream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			mstream.loop_end = 0
		if mstream != null:
			_music.stream = mstream

func is_sound_on() -> bool:
	return bool(SaveManager.setting("sound", true))

func is_music_on() -> bool:
	return bool(SaveManager.setting("music", true))

func play_sfx(name: String) -> void:
	if not is_sound_on():
		return
	var stream = _sfx_cache.get(name, null)
	if stream == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = stream
	p.play()

func play_music() -> void:
	if not is_music_on():
		return
	if _music.stream != null and not _music.playing:
		_music.play()

func stop_music() -> void:
	if _music.playing:
		_music.stop()

func refresh_music() -> void:
	if is_music_on():
		play_music()
	else:
		stop_music()
