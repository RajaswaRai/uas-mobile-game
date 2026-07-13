extends CanvasLayer

const MAX_STRIKES: int = 3
const SUSPECTS_PATH := "res://data/suspects.json"
const CONCLUSION_PATH := "res://data/conclusion.json"

@onready var culprit_row: HBoxContainer = $Control/CenterContainer/Panel/MarginContainer/VBoxContainer/CulpritRow
@onready var weapon_row: HBoxContainer = $Control/CenterContainer/Panel/MarginContainer/VBoxContainer/WeaponRow
@onready var motive_row: HBoxContainer = $Control/CenterContainer/Panel/MarginContainer/VBoxContainer/MotiveRow
@onready var submit_button: Button = $Control/CenterContainer/Panel/MarginContainer/VBoxContainer/SubmitButton
@onready var feedback_label: RichTextLabel = $Control/CenterContainer/Panel/MarginContainer/VBoxContainer/FeedbackLabel
@onready var strikes_label: Label = $Control/CenterContainer/Panel/MarginContainer/VBoxContainer/StrikesLabel
@onready var back_button: Button = $Control/CenterContainer/Panel/MarginContainer/VBoxContainer/TopRow/BackButton
@onready var game_over_panel: Control = $GameOverPanel
@onready var retry_button: Button = $GameOverPanel/RetryButton
@onready var back_to_interrogation_button: Button = $GameOverPanel/BackToInterrogationButton

@onready var confession_panel: Control = $ConfessionPanel
@onready var confession_text_label: RichTextLabel = $ConfessionPanel/Panel/MarginContainer/VBoxContainer/ConfessionText
@onready var confession_continue_button: Button = $ConfessionPanel/Panel/MarginContainer/VBoxContainer/ContinueButton

var suspects: Array = []
var conclusion_data: Dictionary = {}

var culprit_group := ButtonGroup.new()
var weapon_group := ButtonGroup.new()
var motive_group := ButtonGroup.new()

var strikes: int = 0


func _ready() -> void:
	suspects = _load_json_array(SUSPECTS_PATH)
	var parsed = _load_json(CONCLUSION_PATH)
	if parsed is Dictionary:
		conclusion_data = parsed

	_build_row(culprit_row, _suspect_options(suspects), culprit_group)
	_build_row(weapon_row, conclusion_data.get("weapon_options", []), weapon_group)
	_build_row(motive_row, conclusion_data.get("motive_options", []), motive_group)

	culprit_group.pressed.connect(func(_btn): _update_submit_state())
	weapon_group.pressed.connect(func(_btn): _update_submit_state())
	motive_group.pressed.connect(func(_btn): _update_submit_state())

	submit_button.pressed.connect(_on_submit_pressed)
	back_button.pressed.connect(_on_back_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	back_to_interrogation_button.pressed.connect(_on_back_pressed)
	confession_continue_button.pressed.connect(_on_confession_continue_pressed)
	game_over_panel.hide()
	confession_panel.hide()
	strikes_label.text = "Kesalahan: 0/%d" % MAX_STRIKES
	_update_submit_state()


func _suspect_options(suspect_list: Array) -> Array:
	var options: Array = []
	for suspect in suspect_list:
		options.append({"id": suspect.get("id", ""), "name": suspect.get("name", "???")})
	return options


# Opsi yang id-nya cocok dengan sebuah entri bukti asli (mis. "murder_weapon")
# cuma muncul kalau bukti itu SUDAH didapat pemain — jadi kalau lompat
# langsung ke kesimpulan tanpa investigasi, senjata/motif yang benar tidak
# akan kelihatan sampai bukti pendukungnya benar-benar ditemukan.
# Opsi pengecoh (yang id-nya bukan bukti sungguhan) selalu muncul.
func _build_row(row: HBoxContainer, options: Array, group: ButtonGroup) -> void:
	for child in row.get_children():
		child.queue_free()

	for option in options:
		var option_id: String = option.get("id", "")
		if EvidenceManager.evidence_database.has(option_id) and not EvidenceManager.has_evidence(option_id):
			continue

		var button := Button.new()
		button.text = option.get("name", "???")
		button.toggle_mode = true
		button.button_group = group
		button.custom_minimum_size = Vector2(130, 56)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD
		button.set_meta("option_id", option_id)
		row.add_child(button)


func _load_json(path: String):
	if not FileAccess.file_exists(path):
		push_error("File tidak ditemukan: %s" % path)
		return null
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	return JSON.parse_string(text)


func _load_json_array(path: String) -> Array:
	var parsed = _load_json(path)
	if parsed is Array:
		return parsed
	return []


func _update_submit_state() -> void:
	var all_picked: bool = (
		culprit_group.get_pressed_button() != null
		and weapon_group.get_pressed_button() != null
		and motive_group.get_pressed_button() != null
	)
	submit_button.disabled = not all_picked


func _on_submit_pressed() -> void:
	var culprit_btn := culprit_group.get_pressed_button()
	var weapon_btn := weapon_group.get_pressed_button()
	var motive_btn := motive_group.get_pressed_button()
	if culprit_btn == null or weapon_btn == null or motive_btn == null:
		return

	var picked_culprit: String = culprit_btn.get_meta("option_id")
	var picked_weapon: String = weapon_btn.get_meta("option_id")
	var picked_motive: String = motive_btn.get_meta("option_id")

	var correct: bool = (
		picked_culprit == conclusion_data.get("correct_culprit", "")
		and picked_weapon == conclusion_data.get("correct_weapon", "")
		and picked_motive == conclusion_data.get("correct_motive", "")
	)

	if correct:
		feedback_label.text = "[color=lime]Kesimpulan Anda benar![/color]"
		submit_button.disabled = true
		_show_confession(picked_culprit)
	else:
		strikes += 1
		strikes_label.text = "Kesalahan: %d/%d" % [strikes, MAX_STRIKES]
		feedback_label.text = "[color=red]Sepertinya ada yang belum tepat. Coba periksa lagi bukti-buktinya.[/color]"
		if strikes >= MAX_STRIKES:
			game_over_panel.show()


# Kesimpulan yang benar baru memicu pengakuan asli si pelaku — bukan
# sebaliknya. Teksnya diambil dari data suspects.json milik pelaku itu.
func _show_confession(culprit_id: String) -> void:
	var text := _get_confession_text(culprit_id)
	if text == "":
		text = "(Tidak ada pengakuan tercatat.)"
	confession_text_label.text = text
	confession_panel.show()


func _get_confession_text(suspect_id: String) -> String:
	for suspect in suspects:
		if suspect.get("id", "") == suspect_id:
			var confession = suspect.get("confession", {})
			if confession is Dictionary:
				return confession.get("text", "")
	return ""


func _on_confession_continue_pressed() -> void:
	SceneFade.goto_scene("res://scenes/EndingScreen.tscn")


func _on_retry_pressed() -> void:
	strikes = 0
	strikes_label.text = "Kesalahan: 0/%d" % MAX_STRIKES
	game_over_panel.hide()
	feedback_label.text = ""


# Lompat balik ke daftar tersangka — dipakai kalau pemain sadar butuh
# bukti lagi (mis. lompat langsung ke sini tanpa bukti apa pun terkumpul,
# jadi opsi yang benar belum kelihatan) atau sekadar mau interogasi ulang.
func _on_back_pressed() -> void:
	SceneFade.goto_scene("res://scenes/Day2_Interrogation.tscn")
