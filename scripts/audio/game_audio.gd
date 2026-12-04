extends Node3D

# A bounded pool of spatial one-shot voices. Independent of Pikmin lifetime.
const MAX_VOICES := 12
const MAX_PIKMIN_VOICES := 6
const STREAMS := {
	&"footstep": preload("res://assets/audio/footstep.wav"),
	&"whistle": preload("res://assets/audio/whistle.wav"),
	&"throw": preload("res://assets/audio/throw.wav"),
	&"dismiss": preload("res://assets/audio/dismiss.wav"),
	&"select": preload("res://assets/audio/select.wav"),
	&"recruit": preload("res://assets/audio/recruit.wav"),
	&"pikmin_throw": preload("res://assets/audio/pikmin_throw.wav"),
	&"landing": preload("res://assets/audio/landing.wav"),
	&"attack": preload("res://assets/audio/attack.wav"),
	&"carry": preload("res://assets/audio/carry.wav"),
	&"death": preload("res://assets/audio/death.wav"),
}
const PIKMIN_EVENTS := [&"recruit", &"pikmin_throw", &"landing", &"attack", &"carry", &"death"]
var voices: Array[AudioStreamPlayer3D] = []
var events: Array[StringName] = []
var dropped_events: int = 0

func _ready() -> void:
	for i in range(MAX_VOICES):
		var voice := AudioStreamPlayer3D.new()
		voice.max_distance = 30.0
		voice.unit_size = 5.0
		add_child(voice)
		voices.append(voice)
		events.append(&"")

func play_at(event: StringName, world_position: Vector3) -> void:
	if not STREAMS.has(event):
		return
	var slot := -1
	var pikmin_count := 0
	var replaceable := -1
	for i in range(voices.size()):
		if not voices[i].playing:
			if slot == -1:
				slot = i
		elif events[i] in PIKMIN_EVENTS:
			pikmin_count += 1
			if events[i] != &"death":
				replaceable = i
	if event in PIKMIN_EVENTS and pikmin_count >= MAX_PIKMIN_VOICES:
		slot = replaceable if event == &"death" else -1
	elif slot == -1 and (event == &"death" or event not in PIKMIN_EVENTS):
		slot = replaceable
	if slot == -1:
		dropped_events += 1
		return
	var voice := voices[slot]
	voice.stop()
	voice.global_position = world_position
	voice.stream = STREAMS[event]
	voice.volume_db = -16.0 if event in PIKMIN_EVENTS else -10.0
	voice.pitch_scale = randf_range(0.94, 1.06)
	events[slot] = event
	voice.play()
