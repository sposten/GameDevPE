extends Node
## Autoload "Sound": a few voices for effects and two music layers in lockstep.

const VOICES := 6
const QUIET_DB := -60.0

var silent := false  # tests turn this on
var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _calm: AudioStreamPlayer
var _tense: AudioStreamPlayer
var _danger := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = "SFX"
		add_child(voice)
		_voices.append(voice)
	_calm = _music_layer("res://audio/music_calm.wav", 0.0)
	_tense = _music_layer("res://audio/music_tense.wav", QUIET_DB)


func start_music() -> void:
	if not silent and not _calm.playing:
		_calm.play()
		_tense.play()


## `spread` nudges the pitch so a sound heard 200 times stays bearable.
func play(sound: String, spread := 0.06) -> void:
	if silent:
		return
	var voice := _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = load("res://audio/%s.wav" % sound)
	voice.pitch_scale = randf_range(1.0 - spread, 1.0 + spread)
	voice.play()


## 0 = safe, 1 = the tide is at your heels. Fades, so the layer never pops in.
func set_danger(amount: float) -> void:
	_danger = clampf(amount, 0.0, 1.0)


func _process(delta: float) -> void:
	var goal := linear_to_db(maxf(_danger, 0.001))
	_tense.volume_db = lerpf(_tense.volume_db, goal, 1.0 - exp(-3.0 * delta))


func _music_layer(file: String, volume: float) -> AudioStreamPlayer:
	var layer := AudioStreamPlayer.new()
	layer.stream = load(file)
	layer.bus = "Music"
	layer.volume_db = volume
	add_child(layer)
	return layer
