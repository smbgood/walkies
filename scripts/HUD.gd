extends CanvasLayer

@onready var score_label: Label = $MarginContainer/VBox/Score
@onready var health_label: Label = $MarginContainer/VBox/Health
@onready var game_over_label: Label = $GameOver

func update_score(score: int) -> void:
	score_label.text = "Score: %d" % score

func update_health(health: int) -> void:
	health_label.text = "Health: %d" % health

func show_game_over(score: int) -> void:
	game_over_label.visible = true
	game_over_label.text = "Game Over - Score: %d" % score
