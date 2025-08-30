extends Node3D

@onready var path_manager: Node3D = $PathManager
@onready var player: Node3D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var spawner: Node3D = $Spawner

var score: int = 0
var is_game_over: bool = false

func _ready() -> void:
	Engine.time_scale = 1.0
	set_process(true)
	if not has_node("PathManager"):
		var pm := preload("res://scenes/PathManager.tscn").instantiate()
		pm.name = "PathManager"
		add_child(pm)
	if not has_node("Player"):
		var p := preload("res://scenes/Player.tscn").instantiate()
		p.name = "Player"
		add_child(p)
	if not has_node("Spawner"):
		var s := Node3D.new()
		s.name = "Spawner"
		script = preload("res://scripts/Spawner.gd")
		add_child(s)
	if not has_node("HUD"):
		var h := preload("res://scenes/HUD.tscn").instantiate()
		h.name = "HUD"
		add_child(h)

func _process(delta: float) -> void:
	if is_game_over:
		return
	score += int(100 * delta)
	if hud and hud.has_method("update_score"):
		hud.update_score(score)
	# Simple pickup detection
	for a in get_tree().get_nodes_in_group("pickups"):
		if a is Area3D:
			var player := $Player
			if player and a.get_overlapping_bodies().has(player):
				add_score(100)
				a.queue_free()

func add_score(points: int) -> void:
	score += points
	if hud and hud.has_method("update_score"):
		hud.update_score(score)

func game_over() -> void:
	is_game_over = true
	if hud and hud.has_method("show_game_over"):
		hud.show_game_over(score)
