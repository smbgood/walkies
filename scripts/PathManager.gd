extends Node3D

class_name PathManager

@export var segment_scene: PackedScene
@export var segment_length: float = 20.0
@export var visible_segments: int = 12
@export var curve_amplitude: float = 12.0
@export var curve_frequency: float = 0.1
@export var forward_speed: float = 10.0

var accumulated_distance: float = 0.0
var t: float = 0.0
var segments: Array[Node3D] = []

func _ready() -> void:
	if segment_scene == null:
		segment_scene = preload("res://scenes/PathSegment.tscn")
	for i in range(visible_segments):
		var seg := _create_segment(i * segment_length)
		segments.append(seg)

func _process(delta: float) -> void:
	var move_amount := forward_speed * delta
	accumulated_distance += move_amount
	t += delta
	var curve_x := sin(t * TAU * curve_frequency) * curve_amplitude
	global_position.x = curve_x
	for seg in segments:
		seg.translate(Vector3(0, 0, -move_amount))
	if accumulated_distance >= segment_length:
		accumulated_distance -= segment_length
		_recycle_segment()

func _create_segment(z_offset: float) -> Node3D:
	var seg := segment_scene.instantiate() as Node3D
	add_child(seg)
	seg.transform = Transform3D(Basis(), Vector3(0, 0, z_offset))
	return seg

func _recycle_segment() -> void:
	if segments.size() == 0:
		return
	var seg := segments.pop_front()
	var last_z := segments.back().global_position.z if segments.size() > 0 else 0.0
	seg.global_position = Vector3(seg.global_position.x, seg.global_position.y, last_z + segment_length)
	segments.append(seg)

func is_point_on_path(point: Vector3, path_half_width: float = 3.0) -> bool:
	var local_point := to_local(point)
	return abs(local_point.x) <= path_half_width
