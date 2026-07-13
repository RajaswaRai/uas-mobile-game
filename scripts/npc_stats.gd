# npc_stats.gd
class_name NpcStats
extends Resource

enum State { IDLE, WALK, TALK, HURT, DEAD }

# --- Sinyal (Tambahkan baris ini agar tidak error) ---
signal dialogue_added(dialogue_path: String)

# Tambahkan slot untuk memasukkan file animasi sprite yang berbeda-beda
@export var npc_name: String = "NPC"
@export var sprite_frames: SpriteFrames 
@export var quest_ids: Array[String] = []

@export var mood: int = 50
@export_file("*.json") var dialogues: Array[String] = []

# --- Methods ---
func modify_mood(amount: int) -> void:
	mood += amount

func add_dialogue(path: String) -> void:
	if path not in dialogues:
		dialogues.append(path)
		dialogue_added.emit(path) # Sekarang baris ini sudah aman dan tidak error

func remove_dialogue(path: String) -> void:
	dialogues.erase(path)

# Mengambil file dialog spesifik berdasarkan indeks slot di Inspector
func get_dialogue(index: int) -> String:
	if index >= 0 and index < dialogues.size():
		return dialogues[index]
	return ""
