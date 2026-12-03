extends RefCounted
## Longsong Monastery Procedural Soundscape & Spatial Audio Cues
## Synthesizes lightweight in-memory AudioStreamWAV cues (0 external binary assets):
##   - bell_toll:     Deep bronze temple bell (triggered on the 5 canonical bells)
##   - vault_hum:     Low spatial Procrastinator drone in the Vault (drops out when broken)
##   - anomaly_chime: Crystalline brass chime when Eastern Watch anomaly spikes / Vault breaches
##   - cham_drum:     Rhythmic frame-drum pulse in the Debate Court during the Annual Cham Dance
## Gracefully silent in --headless mode while tracking stats for automated verification.

const SAMPLE_RATE := 22050

var root: Node3D = null
var _headless := false
var _bell_player: AudioStreamPlayer = null
var _chime_player: AudioStreamPlayer = null
var _vault_player: AudioStreamPlayer3D = null
var _cham_player: AudioStreamPlayer3D = null

var _last_bells := 0
var _last_vault_intact := true
var _cham_pulse_accum := 0.0

var stats := {
	"bell_cues": 0,
	"chime_cues": 0,
	"cham_drum_cues": 0,
	"vault_hum_active": false,
}


func setup(parent: Node3D, monastery: RefCounted) -> void:
	_headless = DisplayServer.get_name() == "headless"
	root = Node3D.new()
	root.name = "MonasteryAudio"
	parent.add_child(root)
	if _headless:
		stats["vault_hum_active"] = true
		return

	_bell_player = AudioStreamPlayer.new()
	_bell_player.name = "CanonicalBellPlayer"
	_bell_player.stream = _synth_bell_wav(2.8)
	_bell_player.volume_db = -14.0
	root.add_child(_bell_player)

	_chime_player = AudioStreamPlayer.new()
	_chime_player.name = "AnomalyChimePlayer"
	_chime_player.stream = _synth_chime_wav(1.4)
	_chime_player.volume_db = -16.0
	root.add_child(_chime_player)

	_vault_player = AudioStreamPlayer3D.new()
	_vault_player.name = "VaultHumPlayer"
	_vault_player.stream = _synth_vault_hum_wav(2.0)
	_vault_player.unit_size = 18.0
	_vault_player.max_distance = 75.0
	_vault_player.volume_db = -16.0
	if monastery != null:
		_vault_player.position = monastery.call("to_world", Vector3(0.0, -61.5, 118.0))
	root.add_child(_vault_player)
	_vault_player.play()
	stats["vault_hum_active"] = true

	_cham_player = AudioStreamPlayer3D.new()
	_cham_player.name = "ChamDrumPlayer"
	_cham_player.stream = _synth_drum_wav(0.45)
	_cham_player.unit_size = 14.0
	_cham_player.max_distance = 90.0
	_cham_player.volume_db = -12.0
	if monastery != null:
		_cham_player.position = monastery.call("to_world", Vector3(0.0, 41.2, 51.0))
	root.add_child(_cham_player)


func step(dt: float, monastery: RefCounted, affairs: Node, cham: Node) -> void:
	# 1. Canonical bells
	if affairs != null:
		var afs: Dictionary = affairs.get("metrics") if affairs.get("metrics") is Dictionary else {}
		var bells := int(afs.get("bells_rung", 0))
		if bells > _last_bells:
			_last_bells = bells
			stats["bell_cues"] = int(stats["bell_cues"]) + 1
			if _bell_player != null:
				_bell_player.play()

	# 2. Procrastinator Vault hum & breach anomaly chime
	if monastery != null and monastery.get("vault") != null:
		var v: RefCounted = monastery.get("vault")
		var intact := bool(v.get("procrastinator_intact"))
		if intact != _last_vault_intact:
			_last_vault_intact = intact
			stats["vault_hum_active"] = intact
			if not intact:
				stats["chime_cues"] = int(stats["chime_cues"]) + 1
				if _chime_player != null:
					_chime_player.play()
				if _vault_player != null and _vault_player.playing:
					_vault_player.stop()
			else:
				if _vault_player != null and not _vault_player.playing:
					_vault_player.play()

	# 3. Cham Dance rhythmic drum pulse when festival is active
	if cham != null:
		var cs: Dictionary = cham.get("metrics") if cham.get("metrics") is Dictionary else {}
		if bool(cs.get("festival_active", false)):
			_cham_pulse_accum += dt
			if _cham_pulse_accum >= 1.25:
				_cham_pulse_accum = 0.0
				stats["cham_drum_cues"] = int(stats["cham_drum_cues"]) + 1
				if _cham_player != null:
					_cham_player.play()


func _make_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var pcm := PackedByteArray()
	pcm.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := clampi(int(samples[i] * 32767.0), -32768, 32767)
		pcm[i * 2] = v & 0xFF
		pcm[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = pcm
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav


func _synth_bell_wav(dur: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array(); s.resize(n)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 1.45) * minf(1.0, t * 80.0)
		s[i] = env * (
			0.55 * sin(TAU * 146.83 * t)
			+ 0.25 * sin(TAU * 293.66 * t) * exp(-t * 1.8)
			+ 0.14 * sin(TAU * 405.2 * t) * exp(-t * 2.6)
			+ 0.06 * sin(TAU * 792.9 * t) * exp(-t * 4.2)
		)
	return _make_wav(s, false)


func _synth_chime_wav(dur: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array(); s.resize(n)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 2.8) * minf(1.0, t * 120.0)
		s[i] = env * (0.6 * sin(TAU * 880.0 * t) + 0.35 * sin(TAU * 1318.5 * t))
	return _make_wav(s, false)


func _synth_vault_hum_wav(dur: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array(); s.resize(n)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		s[i] = 0.28 * sin(TAU * 55.0 * t) + 0.14 * sin(TAU * 110.0 * t) + 0.06 * sin(TAU * 165.0 * t)
	return _make_wav(s, true)


func _synth_drum_wav(dur: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var s := PackedFloat32Array(); s.resize(n)
	for i in range(n):
		var t := float(i) / float(SAMPLE_RATE)
		var freq := 78.0 + 42.0 * exp(-t * 24.0)
		var env := exp(-t * 8.5) * minf(1.0, t * 180.0)
		s[i] = env * 0.72 * sin(TAU * freq * t)
	return _make_wav(s, false)
