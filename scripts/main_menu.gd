extends CanvasLayer

@onready var play_button: Button = $Control/CenterContainer/VBoxContainer/PlayButton
@onready var how_to_play_button: Button = $Control/CenterContainer/VBoxContainer/HowToPlayButton
@onready var credits_button: Button = $Control/CenterContainer/VBoxContainer/CreditsButton
@onready var credits_panel: Control = $Control/CreditsPanel
@onready var back_button: Button = $Control/CreditsPanel/Panel/MarginContainer/VBoxContainer/BackButton
@onready var how_to_play_panel: Control = $Control/HowToPlayPanel
@onready var how_to_play_back_button: Button = $Control/HowToPlayPanel/Panel/MarginContainer/VBoxContainer/BackButton


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	how_to_play_button.pressed.connect(_on_how_to_play_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	back_button.pressed.connect(_on_back_pressed)
	how_to_play_back_button.pressed.connect(_on_how_to_play_back_pressed)
	credits_panel.hide()
	how_to_play_panel.hide()
	MusicManager.play_music("res://assets/music/lobby.mp3")


func _on_play_pressed() -> void:
	SceneFade.goto_scene("res://scenes/Intro_Cutscene.tscn")


func _on_how_to_play_pressed() -> void:
	how_to_play_panel.show()


func _on_how_to_play_back_pressed() -> void:
	how_to_play_panel.hide()


func _on_credits_pressed() -> void:
	credits_panel.show()


func _on_back_pressed() -> void:
	credits_panel.hide()
