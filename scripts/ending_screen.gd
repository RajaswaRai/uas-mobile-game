extends CanvasLayer

@onready var restart_button: Button = $Control/Panel/MarginContainer/VBoxContainer/RestartButton


func _ready() -> void:
	restart_button.pressed.connect(_on_restart_pressed)


func _on_restart_pressed() -> void:
	EvidenceManager.reset()
	SceneFade.goto_scene("res://scenes/Day1_Investigation.tscn")
