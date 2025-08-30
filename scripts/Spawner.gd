extends Node3D

@export var biker_scene: PackedScene = preload("res://scenes/Biker.tscn")
@export var obstacle_scene: PackedScene = preload("res://scenes/Obstacle.tscn")
@export var pickup_scene: PackedScene = preload("res://scenes/Pickup.tscn")
@export var powerup_scene: PackedScene = preload("res://scenes/Powerup.tscn")

@export var spawn_distance_ahead: float = 80.0
@export var biker_interval: float = 8.0
@export var obstacle_interval: float = 3.0
@export var pickup_interval: float = 5.0
@export var powerup_interval: float = 15.0

var biker_timer := 0.0
var obstacle_timer := 0.0
var pickup_timer := 0.0
var powerup_timer := 0.0

var path_manager: PathManager

func _ready() -> void:
	path_manager = get_tree().root.find_child("PathManager", true, false)
	set_process(true)

func _process(delta: float) -> void:
	biker_timer += delta
	obstacle_timer += delta
	pickup_timer += delta
	powerup_timer += delta

	if biker_timer >= biker_interval:
		biker_timer = 0.0
		_spawn_on_path(biker_scene)
	if obstacle_timer >= obstacle_interval:
		obstacle_timer = 0.0
		_spawn_on_path(obstacle_scene)
	if pickup_timer >= pickup_interval:
		pickup_timer = 0.0
		_spawn_on_path(pickup_scene)
	if powerup_timer >= powerup_interval:
		powerup_timer = 0.0
		_spawn_on_path(powerup_scene)

func _spawn_on_path(scene: PackedScene) -> void:
	if not path_manager:
		return
	var x := randf_range(-3.0, 3.0)
	var z := spawn_distance_ahead
	var node := scene.instantiate() as Node3D
	get_tree().root.find_child("Main", true, false).add_child(node)
	node.global_position = path_manager.to_global(Vector3(x, 0.0, z))
	# Ensure biker faces player
	if node is CharacterBody3D:
		node.look_at(path_manager.to_global(Vector3(x, 0.0, 0.0)), Vector3.UP)
