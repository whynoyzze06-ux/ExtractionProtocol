@tool
extends Script

# Run this in Godot: Script → Run → GenerateAudio.generate_all()
# Creates placeholder .ogg files in assets/audio/

class_name GenerateAudio

static func generate_all() -> void:
	var dir = DirAccess.open("user://../assets/audio/")
	if not dir:
		dir = DirAccess.create_recursive("user://../assets/audio/")
		dir = DirAccess.open("user://../assets/audio/")

	dir.make_dir("music")
	dir.make_dir("sfx")

	_generate_tone("music/ambient.ogg", 440, 30.0, 0.1, true)   # Low hum
	_generate_tone("sfx/pickup.ogg", 880, 0.15, 0.3)             # High pop
	_generate_tone("sfx/heist_complete.ogg", 660, 0.5, 0.4)       # Success chord
	_generate_tone("sfx/cash_register.ogg", 1000, 0.2, 0.3)       # Cha-ching
	_generate_tone("sfx/lockdown.ogg", 220, 1.0, 0.5)             # Low alarm
	_generate_tone("sfx/upgrade.ogg", 880, 0.3, 0.3)              # Upgrade sound
	_generate_tone("sfx/hideout_enter.ogg", 440, 0.4, 0.3)        # Enter hideout

	print("Audio generated in assets/audio/")

static func _generate_tone(path: String, freq: float, duration: float, volume: float, loop: bool = false) -> void:
	var generator = AudioGenerator.new()
	generator.sample_rate = 44100
	generator.channels = 2

	var samples = int(44100 * duration)
	var data = PackedFloat32Array()
	data.resize(samples * 2)

	for i in range(samples):
		var t = i / 44100.0
		var wave = sin(t * freq * 2.0 * PI) * volume
		# Add some harmonics for richness
		wave += sin(t * freq * 4.0 * PI) * volume * 0.3
		wave += sin(t * freq * 6.0 * PI) * volume * 0.1

		# Envelope
		var env = 1.0
		if t < 0.05:
			env = t / 0.05
		elif t > duration - 0.1:
			env = (duration - t) / 0.1
		wave *= env

		data[i * 2] = wave
		data[i * 2 + 1] = wave

	generator.buffer = data
	generator.loop = loop

	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		var stream = AudioStreamOGGVorbis.new()
		stream.data = generator.generate_ogg()
		file.store_buffer(stream.data)
		file.close()
		print("Generated: ", path)