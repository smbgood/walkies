extends Node

signal player_attacked(area: Area3D)
signal player_damaged(amount: int)
signal pickup_collected(points: int)
signal powerup_collected(kind: String)
