extends Control
class_name InterrogationManager

signal back_to_list(suspect_id: String, round_index: int)

const MAX_STRIKES: int = 3

@onready var panel: PanelContainer = $Panel
@onready var content_vbox: VBoxContainer = $Panel/MarginContainer/VBoxContainer
@onready var name_label: Label = $Panel/MarginContainer/VBoxContainer/TopRow/NameLabel
@onready var back_button: Button = $Panel/MarginContainer/VBoxContainer/TopRow/BackButton
@onready var progress_label: Label = $Panel/MarginContainer/VBoxContainer/ProgressLabel
@onready var prev_button: Button = $Panel/MarginContainer/VBoxContainer/StatementRow/PrevButton
@onready var statement_label: RichTextLabel = $Panel/MarginContainer/VBoxContainer/StatementRow/StatementLabel
@onready var next_button: Button = $Panel/MarginContainer/VBoxContainer/StatementRow/NextButton
@onready var feedback_label: RichTextLabel = $Panel/MarginContainer/VBoxContainer/FeedbackLabel
@onready var strikes_label: Label = $Panel/MarginContainer/VBoxContainer/StrikesLabel
@onready var press_button: Button = $Panel/MarginContainer/VBoxContainer/ActionRow/PressButton
@onready var present_button: Button = $Panel/MarginContainer/VBoxContainer/ActionRow/PresentButton
@onready var continue_button: Button = $Panel/MarginContainer/VBoxContainer/ContinueButton
@onready var game_over_panel: Control = $GameOverPanel
@onready var retry_button: Button = $GameOverPanel/RetryButton
@onready var case_file_ui: CaseFileUI = $CaseFileUI

var current_suspect: Dictionary = {}
var rounds: Array = []
var confession: Dictionary = {}
var round_index: int = 0
var stmt_index: int = 0
var strikes: int = 0
var confession_mode: bool = false
var _transitioning: bool = false


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	prev_button.pressed.connect(_on_prev_pressed)
	next_button.pressed.connect(_on_next_pressed)
	press_button.pressed.connect(_on_press_pressed)
	present_button.pressed.connect(_on_present_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	case_file_ui.evidence_selected.connect(_on_evidence_selected)
	game_over_panel.hide()
	continue_button.hide()
	strikes_label.text = "Kesalahan: 0/%d" % MAX_STRIKES


# Dipanggil dari luar (Day2 controller) tiap kali pemain memilih tersangka.
# saved_round_index dipakai supaya progres tahap tersangka ini tidak hilang
# kalau pemain sempat "Kembali" lalu memilihnya lagi nanti.
func start_interrogation(suspect: Dictionary, saved_round_index: int = 0) -> void:
	current_suspect = suspect
	rounds = suspect.get("rounds", [])
	var confession_data = suspect.get("confession", {})
	confession = confession_data if confession_data is Dictionary else {}
	round_index = clampi(saved_round_index, 0, max(rounds.size() - 1, 0))
	stmt_index = 0
	confession_mode = false
	_transitioning = false

	name_label.text = suspect.get("name", "???")
	feedback_label.text = ""
	back_button.show()
	prev_button.show()
	next_button.show()
	press_button.show()
	present_button.show()
	continue_button.hide()
	game_over_panel.hide()

	if round_index >= rounds.size():
		_start_confession()
	else:
		_show_current_statement()


func _current_round_statements() -> Array:
	if round_index >= rounds.size():
		return []
	return rounds[round_index].get("statements", [])


# Panel dialog dianchor ke bawah layar dengan tinggi tetap secara default,
# jadi kalau isinya (statement yang panjang/wrap beberapa baris, dst) lebih
# tinggi dari itu, teksnya akan meluber keluar panel. Samakan tingginya
# dengan kebutuhan konten sebenarnya tiap kali isinya berubah — pola yang
# sama seperti ObjectiveList._update_panel_size().
func _update_panel_size() -> void:
	await get_tree().process_frame
	var content_height: float = content_vbox.get_combined_minimum_size().y
	var margin_extra := 32.0  # margin_top + margin_bottom MarginContainer, plus a little slack
	var total_height := content_height + margin_extra
	panel.custom_minimum_size.y = total_height
	# Panel di-anchor ke bawah layar (anchor_top == anchor_bottom == 1.0).
	# Set offset_top/offset_bottom langsung (bukan lewat "size") supaya sisi
	# bawahnya selalu menempel pas di tepi layar - kalau pakai "size" saja,
	# Godot malah menggeser sisi bawahnya ke atas dan menyisakan celah kosong.
	panel.offset_bottom = 0.0
	panel.offset_top = -total_height


# Tampilkan satu statement dari TAHAP (round) yang sedang aktif. Navigasi
# ◀/▶ cuma pindah antar statement DI DALAM tahap ini — begitu tahap ini
# terbukti kontradiksinya, semua statement-nya hilang dan diganti tahap
# berikutnya (obrolan terasa maju, bukan cuma daftar statis).
func _show_current_statement() -> void:
	feedback_label.text = ""
	var round_statements: Array = _current_round_statements()

	if round_statements.is_empty():
		statement_label.text = "Tidak ada pernyataan."
		progress_label.text = "Tahap %d/%d" % [round_index + 1, max(rounds.size(), 1)]
		prev_button.disabled = true
		next_button.disabled = true
		press_button.disabled = true
		present_button.disabled = true
		_update_panel_size()
		return

	stmt_index = clampi(stmt_index, 0, round_statements.size() - 1)
	var statement: Dictionary = round_statements[stmt_index]
	statement_label.text = statement.get("text", "")
	progress_label.text = "Tahap %d/%d — Pernyataan %d/%d" % [round_index + 1, rounds.size(), stmt_index + 1, round_statements.size()]

	prev_button.disabled = stmt_index <= 0
	next_button.disabled = stmt_index >= round_statements.size() - 1
	press_button.disabled = false
	present_button.disabled = false

	_update_panel_size()


func _on_prev_pressed() -> void:
	if _transitioning:
		return
	if stmt_index > 0:
		stmt_index -= 1
		_show_current_statement()


func _on_next_pressed() -> void:
	if _transitioning:
		return
	var round_statements := _current_round_statements()
	if stmt_index < round_statements.size() - 1:
		stmt_index += 1
		_show_current_statement()


# "Tekan" — ambil info tambahan dari statement yang sedang tampil. Selalu
# aman (tidak pernah kena strike), kadang cuma basa-basi, kadang membuka
# bukti baru ke berkas (lihat field "press_unlocks_evidence" di data).
func _on_press_pressed() -> void:
	if confession_mode or _transitioning:
		return
	var round_statements := _current_round_statements()
	if round_statements.is_empty():
		return

	var statement: Dictionary = round_statements[stmt_index]
	var press_text: String = statement.get("press_text", "")
	if press_text == "":
		press_text = "(Tidak ada info tambahan yang mau diungkap.)"

	var unlock_id: String = statement.get("press_unlocks_evidence", "")
	var unlocked_now := false
	if unlock_id != "" and not EvidenceManager.has_evidence(unlock_id):
		EvidenceManager.collect_evidence(unlock_id)
		unlocked_now = true

	if unlocked_now:
		_play_sound(true)
		feedback_label.text = "[color=cyan]%s[/color]\n[color=lime]Bukti baru ditambahkan ke berkas![/color]" % press_text
	else:
		feedback_label.text = "[color=cyan]%s[/color]" % press_text

	_update_panel_size()


func _on_present_pressed() -> void:
	if confession_mode or _transitioning:
		return
	case_file_ui.open("select")


func _on_evidence_selected(evidence_id: String) -> void:
	if confession_mode or _transitioning:
		return

	var round_statements := _current_round_statements()
	if round_statements.is_empty():
		return

	_play_sfx("res://assets/music/objection.mp3")

	var statement: Dictionary = round_statements[stmt_index]
	var contradicts = statement.get("contradicts", null)

	if contradicts != null and contradicts == evidence_id:
		_handle_correct(statement)
	else:
		_handle_wrong()


func _handle_correct(statement: Dictionary) -> void:
	_transitioning = true
	prev_button.hide()
	next_button.hide()
	press_button.hide()
	present_button.hide()

	_play_sound(true)
	feedback_label.text = "[color=lime]Kontradiksi ditemukan![/color] " + statement.get("reveal_text", "")

	round_index += 1
	stmt_index = 0

	# Tunggu pemain menekan "Lanjut" sendiri (bukan otomatis maju abis timer)
	# supaya sempat membaca reveal_text-nya dulu.
	continue_button.text = "Lanjut ▶"
	continue_button.show()
	_update_panel_size()


func _handle_wrong() -> void:
	strikes += 1
	strikes_label.text = "Kesalahan: %d/%d" % [strikes, MAX_STRIKES]
	feedback_label.text = "[color=red]Bukti itu tidak berhubungan dengan pernyataan ini.[/color]"
	_play_sound(false)
	if strikes >= MAX_STRIKES:
		_show_game_over()


func _show_game_over() -> void:
	game_over_panel.show()


func _on_retry_pressed() -> void:
	strikes = 0
	strikes_label.text = "Kesalahan: 0/%d" % MAX_STRIKES
	game_over_panel.hide()
	# Gagal total = kembali ke daftar tersangka, bukan cuma ulang orang yang sama.
	back_to_list.emit(current_suspect.get("id", ""), round_index)


func _on_back_pressed() -> void:
	if confession_mode:
		return
	back_to_list.emit(current_suspect.get("id", ""), round_index)


func _start_confession() -> void:
	confession_mode = true
	feedback_label.text = ""
	back_button.hide()
	prev_button.hide()
	next_button.hide()
	press_button.hide()
	present_button.hide()

	# Sebagian tersangka (mis. Rina) membongkar info baru begitu mengaku,
	# yang membuka bukti baru buat dipakai ke tersangka lain. Bisa satu bukti
	# (String) atau beberapa sekaligus (Array).
	var unlocks = current_suspect.get("unlocks_on_confession", null)
	if unlocks is String and unlocks != "":
		if not EvidenceManager.has_evidence(unlocks):
			EvidenceManager.collect_evidence(unlocks)
	elif unlocks is Array:
		for uid in unlocks:
			if uid is String and uid != "" and not EvidenceManager.has_evidence(uid):
				EvidenceManager.collect_evidence(uid)

	if current_suspect.get("final_culprit", false):
		# Pelaku sebenarnya BELUM mengaku di sini — detektif harus menyusun
		# kesimpulan (pelaku/senjata/motif) dulu. Pengakuan aslinya baru
		# terungkap di ConclusionForm setelah kesimpulannya benar.
		# Baris ini narasi/batin detektif, bukan ucapan tersangka — jangan
		# tampil seolah Rudi yang bicara.
		name_label.text = "Detektif"
		progress_label.text = "Semua Kontradiksi Terbongkar"
		statement_label.text = "Sepertinya semua kontradiksi Anda sudah terbongkar. Saatnya menyusun kesimpulan kasus ini."
		continue_button.text = "Susun Kesimpulan"
	else:
		progress_label.text = "Pengakuan"
		statement_label.text = confession.get("text", "")
		continue_button.text = "Lanjut"

	continue_button.show()
	_update_panel_size()


func _on_continue_pressed() -> void:
	if _transitioning and not confession_mode:
		# Pemain menekan "Lanjut" setelah kontradiksi baru saja terbukti benar.
		_transitioning = false
		continue_button.hide()
		prev_button.show()
		next_button.show()
		press_button.show()
		present_button.show()

		if round_index >= rounds.size():
			_start_confession()
		else:
			_show_current_statement()
		return

	if not confession_mode:
		return

	if current_suspect.get("final_culprit", false):
		SceneFade.goto_scene("res://scenes/ConclusionForm.tscn")
	else:
		# Bukan pelaku sebenarnya — cuma balik ke daftar tersangka buat
		# lanjut menginterogasi yang lain, bukan langsung ke ending.
		back_to_list.emit(current_suspect.get("id", ""), rounds.size())


func _play_sound(correct: bool) -> void:
	_play_sfx("res://assets/sounds/power_up.wav" if correct else "res://assets/sounds/hurt.wav")


func _play_sfx(path: String) -> void:
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream = load(path)
	player.finished.connect(player.queue_free)
	player.play()
