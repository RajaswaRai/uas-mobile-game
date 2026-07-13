extends Node
# EvidenceManager.gd
# Autoload/singleton — daftarkan di Project Settings > Autoload

signal evidence_added(evidence_id: String)

@export var case_database_path: String = "res://data/case.json"

var evidence_database: Dictionary = {}   # id -> { "id", "name", "description" }
var collected: Array[String] = []
var flags: Dictionary = {}   # penanda kejadian lepas-bukti, mis. "cctv_examined"


func _ready() -> void:
	_load_case_database()


func _load_case_database() -> void:
	if not FileAccess.file_exists(case_database_path):
		push_warning("File case database tidak ditemukan: %s" % case_database_path)
		return

	var file = FileAccess.open(case_database_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(json_string)
	if parsed is Array:
		for evidence in parsed:
			if evidence.has("id"):
				evidence_database[evidence["id"]] = evidence
		# Bukti tertentu (mis. laporan otopsi awal) sudah di tangan detektif
		# sejak sebelum Hari 1 dimulai — tidak perlu ditemukan dulu di TKP.
		for evidence_id in evidence_database.keys():
			if evidence_database[evidence_id].get("starting_evidence", false):
				collect_evidence(evidence_id)
	else:
		push_error("Format case_database.json salah, harus berupa Array of Dictionary.")


func collect_evidence(evidence_id: String) -> void:
	if not evidence_database.has(evidence_id):
		push_error("Evidence ID tidak ditemukan di database: %s" % evidence_id)
		return
	if evidence_id in collected:
		return

	collected.append(evidence_id)
	evidence_added.emit(evidence_id)
	print("Bukti didapat: ", evidence_database[evidence_id].get("name", evidence_id))


func has_evidence(evidence_id: String) -> bool:
	return evidence_id in collected


func get_collected_evidence() -> Array:
	var result: Array = []
	for evidence_id in collected:
		result.append(evidence_database[evidence_id])
	return result


# Cuma bukti yang ditandai "day1" (bukti fisik di TKP) yang dihitung buat
# menyelesaikan Hari 1 — bukti yang baru kebuka lewat Press/pengakuan di
# interogasi Hari 2 (mis. murder_weapon, motive_document) tidak ikut dihitung,
# soalnya itu memang belum bisa didapat sebelum Hari 2.
func is_investigation_complete() -> bool:
	var day1_total := 0
	var day1_collected := 0
	for evidence_id in evidence_database.keys():
		if evidence_database[evidence_id].get("day1", false):
			day1_total += 1
			if evidence_id in collected:
				day1_collected += 1
	return day1_total > 0 and day1_collected >= day1_total


# Ganti isi "log" bukti yang sudah ada dengan versi lengkapnya ("full_log")
# — dipakai kalau bukti awalnya cuma tampil samar sampai pemain melakukan
# sesuatu (mis. minta Toni tarik log dari kartu akses).
func reveal_full_log(evidence_id: String) -> void:
	if not evidence_database.has(evidence_id):
		return
	var data: Dictionary = evidence_database[evidence_id]
	if data.has("full_log"):
		data["log"] = data["full_log"]


func set_flag(flag_name: String, value: bool = true) -> void:
	flags[flag_name] = value


func get_flag(flag_name: String) -> bool:
	return flags.get(flag_name, false)


func reset() -> void:
	collected.clear()
	flags.clear()
	# Muat ulang database dari file supaya field yang sempat diubah saat
	# main (mis. reveal_full_log) balik ke kondisi awal buat playthrough baru.
	evidence_database.clear()
	_load_case_database()
