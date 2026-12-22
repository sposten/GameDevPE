extends SceneTree
## Makes every sound in the game from sine waves and noise.
## Run: godot --headless --path . -s tools/make_sounds.gd

const RATE := 22050
const BPM := 90.0

var _noise := RandomNumberGenerator.new()


func _init() -> void:
	_noise.seed = 7
	_save("jump", 0.16, func(t: float) -> float: return _chirp(t, 320.0, 1900.0) * _fade(t, 0.16) * 0.4)
	_save("land", 0.12, func(t: float) -> float: return (_noise.randf_range(-0.5, 0.5) + _sine(t, 90.0)) * _fade(t, 0.12) * 0.4)
	_save("hurt", 0.30, func(t: float) -> float: return signf(_chirp(t, 260.0, -350.0)) * _fade(t, 0.30) * 0.22)
	_save("lamp", 0.90, func(t: float) -> float:
		var second := _sine(t, 988.0) * _fade(t - 0.12, 0.78) if t > 0.12 else 0.0
		return (_sine(t, 659.0) * _fade(t, 0.6) + second) * 0.28)
	_save("surge", 0.80, func(t: float) -> float: return _low_noise(0.06) * sin(PI * t / 0.8) * 2.2)
	_save("splash", 0.70, func(t: float) -> float: return _low_noise(0.35) * _fade(t, 0.70) * 1.1)
	var length := 32.0 * 60.0 / BPM  # eight bars of four beats
	_save("music_calm", length, _calm, true)
	_save("music_tense", length, _tense, true)
	quit()


# Four chords, two bars each: A minor, F, C, G. Frequencies in hertz.
const CHORDS := [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [196.0, 261.63, 329.63], [196.0, 246.94, 293.66]]


func _calm(t: float) -> float:
	var beat := t * BPM / 60.0
	var chord: Array = CHORDS[int(beat / 8.0) % 4]
	var within := fmod(beat, 8.0) / 8.0
	var swell := sin(PI * within)  # each chord fades in and out: no clicks
	var pad := 0.0
	for note: float in chord:
		pad += _sine(t, note) * 0.07
	var pluck_age := fmod(beat, 2.0) * 60.0 / BPM
	var note: float = chord[int(beat / 2.0) % 3] * 2.0
	return pad * swell + _sine(t, note) * exp(-5.0 * pluck_age) * minf(1.0, pluck_age * 200.0) * 0.13


func _tense(t: float) -> float:
	var beat := t * BPM / 60.0
	var chord: Array = CHORDS[int(beat / 8.0) % 4]
	var age := fmod(beat, 0.5) * 60.0 / BPM
	var bass := _sine(t, chord[0] / 2.0) + 0.4 * _sine(t, chord[0])
	return bass * exp(-9.0 * age) * minf(1.0, age * 200.0) * 0.28


var _smooth := 0.0


func _low_noise(amount: float) -> float:
	_smooth = lerpf(_smooth, _noise.randf_range(-1.0, 1.0), amount)
	return _smooth


func _sine(t: float, hertz: float) -> float:
	return sin(TAU * hertz * t)


## A tone whose pitch slides by `slide` hertz per second.
func _chirp(t: float, start: float, slide: float) -> float:
	return sin(TAU * (start * t + 0.5 * slide * t * t))


func _fade(t: float, length: float) -> float:
	return minf(1.0, t * 200.0) * pow(clampf(1.0 - t / length, 0.0, 1.0), 1.5)


func _save(file: String, seconds: float, wave: Callable, loop := false) -> void:
	var count := int(seconds * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	var peak := 0.0
	for i in count:
		var value: float = wave.call(float(i) / RATE)
		peak = maxf(peak, absf(value))
		bytes.encode_s16(i * 2, int(clampf(value, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	print("%-12s %6.2f s  peak %.2f  %s" % [file, seconds, peak, error_string(stream.save_to_wav("res://audio/%s.wav" % file))])
