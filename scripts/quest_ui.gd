extends Control
class_name QuestUI

@onready var header_label: Label = $Panel/MarginContainer/VBoxContainer/HeaderLabel
@onready var quest_list_container: VBoxContainer = $Panel/MarginContainer/VBoxContainer/ScrollContainer/QuestListContainer
@onready var close_button: Button = $Panel/MarginContainer/VBoxContainer/CloseButton


func _ready() -> void:
	hide()
	close_button.pressed.connect(_on_close_pressed)
	# Daftarkan diri ke QuestManager supaya open_quest_panel() bisa memanggil setup()
	QuestManager.register_ui(self)


# Dipanggil otomatis oleh QuestManager.open_quest_panel()
func setup(npc_data: NpcStats, available_quests: Array) -> void:
	header_label.text = npc_data.npc_name

	# Bersihkan daftar quest lama
	for child in quest_list_container.get_children():
		child.queue_free()

	if available_quests.is_empty():
		var empty_label := Label.new()
		empty_label.text = "Tidak ada quest tersedia saat ini."
		quest_list_container.add_child(empty_label)
		return

	for quest_data in available_quests:
		_add_quest_entry(quest_data)


func _add_quest_entry(quest_data: Dictionary) -> void:
	var entry := VBoxContainer.new()
	entry.add_theme_constant_override("separation", 4)

	var title_label := Label.new()
	title_label.text = quest_data.get("title", "Quest Tanpa Nama")
	title_label.add_theme_font_size_override("font_size", 16)
	entry.add_child(title_label)

	var desc_label := Label.new()
	desc_label.text = quest_data.get("description", "")
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	entry.add_child(desc_label)

	var accept_button := Button.new()
	accept_button.text = "Terima Quest"
	accept_button.pressed.connect(_on_accept_pressed.bind(quest_data.get("id", "")))
	entry.add_child(accept_button)

	var separator := HSeparator.new()
	entry.add_child(separator)

	quest_list_container.add_child(entry)


func _on_accept_pressed(quest_id: String) -> void:
	QuestManager.accept_quest(quest_id)
	# Opsional: langsung tutup panel setelah menerima quest.
	# Hapus baris di bawah kalau kamu mau panel tetap terbuka.
	close()


func _on_close_pressed() -> void:
	close()


func close() -> void:
	QuestManager.close_quest_panel()
