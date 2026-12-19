class_name ToneBank
extends RefCounted
## The games' sounds. The tile notes are made in code (exact C-major pentatonic pitches, which the
## by-ear games depend on). The effects (a happy chime for success, a gentle "boop-boop" for a
## try-again, a soft "shh" for too early, ...) come from assets/audio/sfx (made with OpenArt); if a
## file is missing, the matching code-made sound plays instead. Never harsh.

const _MIX_RATE: int = 22050
const _VOLUME: float = 0.35
const _SFX_DIR: String = "res://assets/audio/sfx/"
## C-major pentatonic (C5 D5 E5 G5 A5 C6, then D6 E6 G6): any order sounds pleasant.
const _TILE_FREQUENCIES: Array[float] = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5, 1174.66, 1318.51, 1567.98]

var _tile_cache: Dictionary[int, AudioStreamWAV] = {}
var _effects: Dictionary[String, AudioStreamWAV] = {}


func tile_note(index: int) -> AudioStreamWAV:
	if not _tile_cache.has(index):
		var frequency: float = _TILE_FREQUENCIES[index % _TILE_FREQUENCIES.size()]
		_tile_cache[index] = _make_stream([frequency], 0.45)
	return _tile_cache[index]


func success_chime() -> AudioStreamWAV:
	return _effect("success", [783.99, 987.77, 1174.66, 1567.98], 0.14)


func try_again() -> AudioStreamWAV:
	return _effect("try_again", [392.0, 329.63], 0.22)


## A soft "shh" for tapping too early: quieter and lower than try_again.
func shush() -> AudioStreamWAV:
	return _effect("shush", [261.63, 220.0], 0.16)


## A bright, high "ding" (Sound Stop: tap!).
func high_bell() -> AudioStreamWAV:
	return _effect("bell", [1567.98, 2093.0], 0.18)


## A low, soft "dum" (Sound Stop: don't tap).
func low_drum() -> AudioStreamWAV:
	return _effect("drum", [110.0, 98.0], 0.22)


## A happy jingle for finishing a game.
func celebration() -> AudioStreamWAV:
	return _effect("celebrate", [783.99, 987.77, 1174.66, 1567.98, 1174.66, 1567.98], 0.16)


## A twinkle for a special win (a treasure, a garden won).
func sparkle() -> AudioStreamWAV:
	return _effect("star", [1567.98, 1760.0, 2093.0], 0.1)


## A cheerful rise for the next stop opening on the Adventure path.
func unlock() -> AudioStreamWAV:
	return _effect("unlock", [523.25, 659.25, 783.99, 1046.5], 0.12)


## A light card turning over.
func card_flip() -> AudioStreamWAV:
	return _effect("card_flip", [1046.5], 0.05)


## A soft pop as something is put in place.
func pop() -> AudioStreamWAV:
	return _effect("pop", [659.25], 0.08)


## The file assets/audio/sfx/<name>.wav, or (missing) the notes `frequencies` made in code.
func _effect(name: String, frequencies: Array[float], note_seconds: float) -> AudioStreamWAV:
	if not _effects.has(name):
		var path: String = _SFX_DIR + name + ".wav"
		var stream: AudioStreamWAV = null
		if ResourceLoader.exists(path):
			stream = load(path) as AudioStreamWAV
		_effects[name] = stream if stream != null else _make_stream(frequencies, note_seconds)
	return _effects[name]


## Plays `frequencies` one after another, each lasting `note_seconds`, as 16-bit mono PCM.
static func _make_stream(frequencies: Array[float], note_seconds: float) -> AudioStreamWAV:
	var samples_per_note: int = int(note_seconds * float(_MIX_RATE))
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples_per_note * frequencies.size() * 2)
	var offset: int = 0
	for frequency: float in frequencies:
		for i: int in samples_per_note:
			var t: float = float(i) / float(_MIX_RATE)
			var progress: float = float(i) / float(samples_per_note)
			var attack: float = minf(1.0, progress / 0.05)
			var decay: float = pow(1.0 - progress, 2.0)
			# A little second harmonic makes it sound like a soft bell rather than a beep.
			var wave: float = sin(TAU * frequency * t) + 0.25 * sin(TAU * frequency * 2.0 * t)
			var value: int = int(clampf(wave * attack * decay * _VOLUME, -1.0, 1.0) * 32767.0)
			data.encode_s16(offset, value)
			offset += 2
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = _MIX_RATE
	stream.stereo = false
	stream.data = data
	return stream
