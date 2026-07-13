extends Node2D

@onready var case_file_ui: CaseFileUI = $CanvasLayer/CaseFileUI
@onready var case_file_button: Button = $CanvasLayer/CaseFileButton
@onready var next_day_button: Button = $CanvasLayer/NextDayButton

var _transitioning: bool = false
var _narration_active: bool = false
var _next_day_tween: Tween = null


func _ready() -> void:
	EvidenceManager.evidence_added.connect(_on_evidence_added)
	case_file_button.pressed.connect(_on_case_file_button_pressed)
	next_day_button.pressed.connect(_on_next_day_button_pressed)
	next_day_button.hide()
	MusicManager.play_music("res://assets/music/lobby.mp3")

	_show_narration("Detektif", "Pak Budi, manager kantor ini, ditemukan tewas di ruangannya sore tadi. Periksa TKP dan kumpulkan semua bukti yang bisa ditemukan.")


func _show_narration(name_text: String, text: String) -> void:
	_narration_active = true
	DialogueManager.show_message(name_text, text)


func _unhandled_input(event: InputEvent) -> void:
	if _narration_active and event.is_action_pressed("interact"):
		_narration_active = false
		DialogueManager.hide_dialogue()


func _on_case_file_button_pressed() -> void:
	case_file_ui.open("view")


func _on_evidence_added(_evidence_id: String) -> void:
	if _transitioning:
		return
	if EvidenceManager.is_investigation_complete():
		_transitioning = true
		# Tunggu dialog "periksa bukti" yang sedang tampil (kalau ada) ditutup
		# dulu oleh pemain, supaya tidak tumpang tindih dengan tombolnya.
		if DialogueManager.is_showing():
			await DialogueManager.message_hidden
		await get_tree().create_timer(0.4).timeout
		_show_next_day_button()


func _show_next_day_button() -> void:
	next_day_button.modulate.a = 1.0
	next_day_button.show()

	_next_day_tween = create_tween()
	_next_day_tween.set_loops()
	_next_day_tween.tween_property(next_day_button, "modulate:a", 0.5, 0.6)
	_next_day_tween.tween_property(next_day_button, "modulate:a", 1.0, 0.6)


func _on_next_day_button_pressed() -> void:
	if _next_day_tween:
		_next_day_tween.kill()
		_next_day_tween = null
	next_day_button.hide()
	_start_day_end_narration()


func _start_day_end_narration() -> void:
	_show_narration("Detektif", "Semua bukti sudah terkumpul. Hari sudah gelap, saatnya pulang dan menyusun strategi untuk interogasi besok.")
	await DialogueManager.message_hidden
	SceneFade.goto_scene("res://scenes/Day2_Interrogation.tscn")
