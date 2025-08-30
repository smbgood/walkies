extends CharacterBody3D

@export var speed: float = 14.0
@export var warn_time: float = 1.5
@export var reaction_window: float = 0.8

var warned: bool = false
var can_be_stunned: bool = false
var alive: bool = true

@onready var audio: AudioStreamPlayer = $Crescendo

func _ready() -> void:
	set_physics_process(true)
	_start_warn()

func _physics_process(delta: float) -> void:
	if not alive:
		return
	velocity.z = -speed
	move_and_slide()
	# If passes the player without being hit, damage player
	var player := get_tree().root.find_child("Player", true, false)
	if player and global_position.z <= player.global_position.z - 1.0:
		if alive:
			# hit the player
			if player.has_method("_apply_damage"):
				player._apply_damage(25)
			queue_free()

func _start_warn() -> void:
	warned = true
	can_be_stunned = false
	# synthetic crescendo via volume increase over time
	audio.volume_db = -30
	# generate a simple sine tone crescendo
	var gen := audio.stream as AudioStreamGenerator
	var playback := audio.play()
	var mix_rate := gen.mix_rate
	var phase := 0.0
	var freq := 440.0
	while audio.get_playback_position() < warn_time:
		var frames := AudioServer.get_mix_time() * mix_rate
		frames = clampi(int(frames), 256, 2048)
		var buf := AudioStreamGeneratorPlayback.cast(playback)
		if buf.can_push_buffer(frames):
			var ab := AudioFrameArray.new(frames)
			for i in frames:
				var sample := sin(phase * TAU)
				var t := float(i) / float(frames)
				var amp := lerp(0.05, 0.5, clamp(t, 0.0, 1.0))
				ab[i] = AudioFrame(sample * amp, sample * amp)
				phase += freq / mix_rate
			buf.push_buffer(ab)
		await get_tree().process_frame
	var steps := 15
	for i in steps:
		await get_tree().create_timer(warn_time / steps).timeout
		audio.volume_db = lerp(-30.0, 0.0, float(i + 1) / steps)
	can_be_stunned = true
	await get_tree().create_timer(reaction_window).timeout
	can_be_stunned = false

func on_attacked() -> void:
	if not alive:
		return
	if can_be_stunned:
		alive = false
		audio.stop()
		queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE:
		var player := get_tree().root.find_child("Player", true, false)
		if player:
			player.connect("tree_exiting", Callable(self, "queue_free"))
