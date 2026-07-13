extends CanvasLayer

@export var intro_path: String = "res://data/intro.json"

@onready var text_label: RichTextLabel = $Control/CenterContainer/VBoxContainer/TextLabel
@onready var next_button: Button = $Control/CenterContainer/VBoxContainer/ButtonRow/NextButton
@onready var skip_button: Button = $Control/SkipButton

var lines: Array = []
var index: int = 0


func _ready() -> void:
	_load_lines()
	next_button.pressed.connect(_on_next_pressed)
	skip_button.pressed.connect(_on_skip_pressed)
	_show_line()


func _load_lines() -> void:
	if not FileAccess.file_exists(intro_path):
		push_warning("File intro tidak ditemukan: %s" % intro_path)
		return
	var file = FileAccess.open(intro_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(json_string)
	if parsed is Array:
		lines = parsed
	else:
		push_error("Format intro.json salah, harus berupa Array of String.")


func _show_line() -> void:
	if index >= lines.size():
		_finish()
		return

	text_label.text = lines[index]
	next_button.text = "Mulai Investigasi ▶" if index == lines.size() - 1 else "Lanjut ▶"


func _on_next_pressed() -> void:
	index += 1
	_show_line()


func _on_skip_pressed() -> void:
	_finish()


func _finish() -> void:
	SceneFade.goto_scene("res://scenes/Day1_Investigation.tscn")
