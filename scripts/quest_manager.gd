extends Node
# QuestManager.gd
# Autoload/singleton — daftarkan di Project Settings > Autoload

signal quest_accepted(quest_id: String)
signal quest_completed(quest_id: String)
signal quest_progress_updated(quest_id: String, current: int, required: int)
signal panel_closed

# --- Format tiap entri quest di database JSON ---
# {
#   "id": "quest_001",
#   "title": "Kumpulkan 5 Apel",
#   "description": "Bawa 5 apel ke NPC ini",
#   "objective_type": "collect",   # collect, kill, talk, dll (bebas sesuai kebutuhan)
#   "target_id": "apple",
#   "required_amount": 5,
#   "reward": { "gold": 50, "exp": 20 }
# }

@export var quest_database_path: String = "res://data/quests.json"

var quest_database: Dictionary = {}          # id -> data quest (hasil load JSON)
var active_quests: Dictionary = {}           # id -> { "data": Dictionary, "progress": int }
var completed_quests: Array[String] = []

var quest_ui: Control = null                 # di-assign lewat register_ui()
var current_npc: Node = null                 # NPC yang sedang membuka panel (opsional, buat auto next_step)


func _ready() -> void:
	_load_quest_database()


# Panggil ini sekali dari scene UI quest kamu, misal di _ready() UI-nya:
# QuestManager.register_ui(self)
func register_ui(ui_node: Control) -> void:
	quest_ui = ui_node


func _load_quest_database() -> void:
	if not FileAccess.file_exists(quest_database_path):
		push_warning("File quest database tidak ditemukan: %s" % quest_database_path)
		return

	var file = FileAccess.open(quest_database_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(json_string)
	if parsed is Array:
		for quest in parsed:
			if quest.has("id"):
				quest_database[quest["id"]] = quest
	else:
		push_error("Format quest_database.json salah, harus berupa Array of Dictionary.")


# =========================================================
# --- Dipanggil dari NPC (step_quest) saat interaksi ---
# =========================================================
# npc: opsional, referensi NPC pemanggil supaya bisa auto next_step()
#      saat panel ditutup (lihat _on_panel_closed di bawah).
func open_quest_panel(npc_data: NpcStats, npc: Node = null) -> void:
	current_npc = npc
	print(npc_data.npc_name, ": membuka quest panel")

	if npc:
		panel_closed.connect(_on_panel_closed.bind(npc), CONNECT_ONE_SHOT)

	if quest_ui and quest_ui.has_method("setup"):
		quest_ui.setup(npc_data, get_available_quests(npc_data))
		quest_ui.show()
	else:
		push_warning("Quest UI belum di-register lewat register_ui(). Panggil close_quest_panel() manual jika perlu.")


func close_quest_panel() -> void:
	if quest_ui:
		quest_ui.hide()
	panel_closed.emit()
	current_npc = null


func _on_panel_closed(npc: Node) -> void:
	if is_instance_valid(npc) and npc.has_method("next_step"):
		npc.next_step()


# --- Daftar quest yang bisa diberikan NPC tertentu ---
# npc_data.quest_ids diharapkan berupa Array[String] di resource NpcStats
func get_available_quests(npc_data: NpcStats) -> Array:
	var result: Array = []
	var quest_ids: Array = npc_data.get("quest_ids") if npc_data.get("quest_ids") != null else []

	for quest_id in quest_ids:
		if quest_id in completed_quests:
			continue
		if active_quests.has(quest_id):
			continue
		if quest_database.has(quest_id):
			result.append(quest_database[quest_id])
	return result


# --- Terima quest ---
func accept_quest(quest_id: String) -> void:
	if not quest_database.has(quest_id):
		push_error("Quest ID tidak ditemukan di database: %s" % quest_id)
		return
	if active_quests.has(quest_id) or quest_id in completed_quests:
		return

	active_quests[quest_id] = {
		"data": quest_database[quest_id],
		"progress": 0
	}
	quest_accepted.emit(quest_id)
	print("Quest diterima: ", quest_database[quest_id].get("title", quest_id))


# --- Update progress quest, panggil dari sistem lain ---
# contoh: QuestManager.update_progress("quest_001") saat player memungut 1 apel
func update_progress(quest_id: String, amount: int = 1) -> void:
	if not active_quests.has(quest_id):
		return

	var quest: Dictionary = active_quests[quest_id]
	quest["progress"] += amount
	var required: int = quest["data"].get("required_amount", 1)

	quest_progress_updated.emit(quest_id, quest["progress"], required)

	if quest["progress"] >= required:
		complete_quest(quest_id)


# --- Selesaikan quest & beri reward ---
func complete_quest(quest_id: String) -> void:
	if not active_quests.has(quest_id):
		return

	var quest: Dictionary = active_quests[quest_id]
	_give_reward(quest["data"].get("reward", {}))

	active_quests.erase(quest_id)
	completed_quests.append(quest_id)
	quest_completed.emit(quest_id)
	print("Quest selesai: ", quest["data"].get("title", quest_id))


func _give_reward(reward: Dictionary) -> void:
	for key in reward.keys():
		match key:
			"gold":
				print("Dapat gold: ", reward[key])
				# PlayerInventory.add_gold(reward[key])
			"exp":
				print("Dapat exp: ", reward[key])
				# PlayerStats.add_exp(reward[key])
			_:
				print("Reward tidak dikenal: ", key, " = ", reward[key])


func is_quest_active(quest_id: String) -> bool:
	return active_quests.has(quest_id)


func is_quest_completed(quest_id: String) -> bool:
	return quest_id in completed_quests
