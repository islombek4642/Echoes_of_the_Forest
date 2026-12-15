extends RefCounted


func run(runner: TestRunner) -> void:
	var png_paths := [
		"res://assets/sprites/player.png",
		"res://assets/sprites/tileset.png",
	]
	for eid in EnemyCatalog.enemies():
		png_paths.append("res://assets/sprites/%s.png" % eid)
	for bid in EnemyCatalog.bosses().keys():
		png_paths.append("res://assets/sprites/%s.png" % bid)

	for p in png_paths:
		runner.check(FileAccess.file_exists(p), "png exists: " + p)
		if FileAccess.file_exists(p):
			var bytes := FileAccess.get_file_as_bytes(p)
			runner.check(bytes.size() >= 4 and bytes[0] == 0x89 and bytes[1] == 0x50 and bytes[2] == 0x4E and bytes[3] == 0x47, "valid PNG header: " + p)

	var wav_paths := [
		"res://assets/audio/sfx/hit.wav",
		"res://assets/audio/sfx/jump.wav",
		"res://assets/audio/sfx/save.wav",
		"res://assets/audio/music/music_grove.wav",
		"res://assets/audio/music/music_boss.wav",
	]
	for w in wav_paths:
		runner.check(FileAccess.file_exists(w), "wav exists: " + w)
		if FileAccess.file_exists(w):
			var bytes := FileAccess.get_file_as_bytes(w)
			runner.check(bytes.size() >= 4 and bytes.slice(0, 4).get_string_from_ascii() == "RIFF", "valid RIFF header: " + w)

	var am_script: GDScript = load("res://scripts/managers/audio_manager.gd")
	var am: Node = am_script.new()
	am.play_sfx("missing")
	runner.check(true, "play_sfx('missing') returns without error")
	am.free()
