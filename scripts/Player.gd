extends CharacterBody3D

class_name Player

@export var lateral_speed: float = 10.0
@export var forward_speed: float = 10.0
@export var gravity: float = 30.0
@export var attack_cooldown: float = 1.0
@export var path_half_width: float = 3.0

var attack_ready: bool = true
var health: int = 100
var invulnerable_time: float = 0.0

var path_manager: PathManager
var signals := preload("res://scripts/GameSignals.gd").new()

func _ready() -> void:
	path_manager = get_tree().root.find_child("PathManager", true, false)
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	# Forward motion is handled by PathManager; player stays near origin in Z.
	var input_dir := 0.0
	if Input.is_action_pressed("ui_left"):
		input_dir -= 1.0
	if Input.is_action_pressed("ui_right"):
		input_dir += 1.0

	velocity.x = input_dir * lateral_speed
	velocity.z = 0
	velocity.y -= gravity * delta
	move_and_slide()

	# Clamp within path width
	if path_manager:
		global_position.x = clamp(global_position.x, -path_half_width, path_half_width)
		var on_path := path_manager.is_point_on_path(global_position, path_half_width)
		if not on_path:
			_apply_damage(10 * delta)

	# cooldowns
	if not attack_ready:
		attack_cooldown -= delta
		if attack_cooldown <= 0:
			attack_ready = true
			attack_cooldown = 1.0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and attack_ready:
		_perform_attack()

func _perform_attack() -> void:
	attack_ready = false
	# Emit an area or signal for nearby enemies to react
	var area := Area3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 2.0
	var cs := CollisionShape3D.new()
	cs.shape = shape
	area.add_child(cs)
	add_child(area)
	area.monitoring = true
	area.monitorable = true
	await get_tree().process_frame
	for body in area.get_overlapping_bodies():
		if body.has_method("on_attacked"):
			body.on_attacked()
	await get_tree().create_timer(0.1).timeout
	area.queue_free()
	# Broadcast for enemies to react
	if signals.has_signal("player_attacked"):
		signals.emit_signal("player_attacked", area)

func _apply_damage(amount: float) -> void:
	health -= int(amount)
	var hud := get_tree().root.find_child("HUD", true, false)
	if hud and hud.has_method("update_health"):
		hud.update_health(health)
	if health <= 0:
		var main := get_tree().root.find_child("Main", true, false)
		if main and main.has_method("game_over"):
			main.game_over()
