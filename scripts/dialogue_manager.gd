# dialogue_manager.gd
extends CanvasLayer

signal message_shown
signal message_hidden
signal choice_made(result: bool)

@onready var control_node: Control = $Control
@onready var name_label: Label = $Control/PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var text_label: RichTextLabel = $Control/PanelContainer/MarginContainer/VBoxContainer/TextLabel
@onready var next_button: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/NextButton
@onready var choice_row: HBoxContainer = $Control/PanelContainer/MarginContainer/VBoxContainer/ChoiceRow
@onready var yes_button: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/ChoiceRow/YesButton
@onready var no_button: Button = $Control/PanelContainer/MarginContainer/VBoxContainer/ChoiceRow/NoButton

func _ready() -> void:
	# Sembunyikan UI dialog saat game pertama kali dimulai
	control_node.hide()
	choice_row.hide()
	next_button.pressed.connect(_on_next_button_pressed)
	yes_button.pressed.connect(_submit_choice.bind(true))
	no_button.pressed.connect(_submit_choice.bind(false))

func show_message(nameText: String, text: String) -> void:
	control_node.show()
	name_label.text = nameText
	text_label.text = text
	next_button.show()
	choice_row.hide()
	message_shown.emit()

	# OPSI EFEK MENGETIK:
	# Jika ingin teks muncul satu per satu, aktifkan kode di bawah ini:
	# text_label.visible_ratio = 0.0
	# var tween = create_tween()
	# tween.tween_property(text_label, "visible_ratio", 1.0, 0.5)

func hide_dialogue() -> void:
	control_node.hide()
	message_hidden.emit()

func is_showing() -> bool:
	return control_node.visible

func is_awaiting_choice() -> bool:
	return choice_row.visible

# Tampilkan pertanyaan Ya/Tidak dan tunggu sampai pemain memilih salah satu.
# Dipakai misalnya buat "Ambil sebagai bukti?" saat memeriksa barang.
func ask(nameText: String, text: String, yes_text: String = "Ya", no_text: String = "Tidak") -> bool:
	control_node.show()
	name_label.text = nameText
	text_label.text = text
	next_button.hide()
	yes_button.text = yes_text
	no_button.text = no_text
	choice_row.show()
	message_shown.emit()

	return await choice_made


func _submit_choice(result: bool) -> void:
	choice_row.hide()
	next_button.show()
	hide_dialogue()
	choice_made.emit(result)


# Kalau ada choice yang lagi nunggu jawaban tapi harus dibatalkan paksa
# (misal pemain jalan menjauh dari barangnya), anggap saja "Tidak".
func force_resolve_choice(result: bool = false) -> void:
	if choice_row.visible:
		_submit_choice(result)


# Tombol "Lanjut" di kotak dialog cukup menyuntikkan tekanan action "interact"
# yang sama seperti menekan tombol keyboard/tombol layar interact — jadi logic
# advance dialog yang sudah ada di npc_base.gd/evidence_item.gd tidak perlu diubah.
func _on_next_button_pressed() -> void:
	var press := InputEventAction.new()
	press.action = "interact"
	press.pressed = true
	Input.parse_input_event(press)

	var release := InputEventAction.new()
	release.action = "interact"
	release.pressed = false
	Input.parse_input_event(release)
