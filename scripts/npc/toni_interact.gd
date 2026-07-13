extends "res://scripts/npc_base.gd"

# Toni pegang akses ke rekaman CCTV & bisa menarik log dari kartu akses.
# Dua urusan ini INDEPENDEN satu sama lain — bisa diminta dalam urutan
# apa pun, atau sekaligus dalam satu obrolan kalau syarat keduanya sudah
# terpenuhi:
#   - CCTV: butuh sudah periksa kamera sendiri dulu (flag "cctv_examined").
#   - Log kartu akses: butuh sudah bawa kartunya (evidence "access_card").

var showing_message: bool = false


func define_interaction_steps() -> Array[Callable]:
	return [ func(): _talk_to_toni() ]


# Override supaya pesan yang ditampilkan lewat DialogueManager.show_message()
# di bawah ini (bukan lewat sistem dialog JSON bawaan NpcBase) bisa ditutup
# dengan menekan interact lagi, sama seperti pola di evidence_item.gd.
func _unhandled_input(event: InputEvent) -> void:
	if player_inside and event.is_action_pressed("interact") and showing_message:
		DialogueManager.hide_dialogue()
		showing_message = false
		return
	super._unhandled_input(event)


func _on_player_exited(body: Node2D) -> void:
	super._on_player_exited(body)
	if body.name == "Player":
		if showing_message:
			DialogueManager.hide_dialogue()
			showing_message = false
		# Kalau pemain kabur pas lagi ditanya, anggap saja "Tidak".
		DialogueManager.force_resolve_choice(false)


func _say(text: String) -> void:
	DialogueManager.show_message(npc_data.npc_name, text)
	showing_message = true
	await DialogueManager.message_hidden


func _talk_to_toni() -> void:
	var has_cctv: bool = EvidenceManager.has_evidence("cctv_lobby")
	var has_card: bool = EvidenceManager.has_evidence("access_card")
	var log_revealed: bool = EvidenceManager.get_flag("access_log_revealed")
	var cctv_examined: bool = EvidenceManager.get_flag("cctv_examined")

	var can_offer_cctv: bool = not has_cctv and cctv_examined
	var can_offer_log: bool = has_card and not log_revealed

	if can_offer_cctv and can_offer_log:
		var give_both: bool = await DialogueManager.ask(
			npc_data.npc_name,
			"Kamu mau minta rekaman CCTV lobi, sekalian aku tarik log dari kartu aksesmu?",
			"Ya, tolong",
			"Nanti saja"
		)
		if give_both:
			EvidenceManager.collect_evidence("cctv_lobby")
			EvidenceManager.reveal_full_log("access_card")
			EvidenceManager.set_flag("access_log_revealed")
			await _say("Ini rekaman CCTV-nya, dan log kartu aksesnya juga udah aku tarik. Coba cek berkas buktimu.")
		else:
			await _say("Oke, bilang aja kalau berubah pikiran.")
		next_step()
		return

	if can_offer_cctv:
		var give_it: bool = await DialogueManager.ask(
			npc_data.npc_name,
			"Kamu mau minta rekaman CCTV lobi sore itu?",
			"Minta rekamannya",
			"Nanti saja"
		)
		if give_it:
			EvidenceManager.collect_evidence("cctv_lobby")
			await _say("Ini rekamannya. Kalau ada apa-apa kabari saja, saya sedia membantu")
		else:
			await _say("Oke, bilang aja kalau butuh.")
		next_step()
		return

	if can_offer_log:
		var pull_log: bool = await DialogueManager.ask(
			npc_data.npc_name,
			"Kamu bawa kartu akses itu? Mau aku tarik log-nya?",
			"Ya, tolong",
			"Belum perlu"
		)
		if pull_log:
			EvidenceManager.reveal_full_log("access_card")
			EvidenceManager.set_flag("access_log_revealed")
			await _say("Sip, sudah aku tarik. Coba cek lagi di berkas buktimu.")
		else:
			await _say("Oke, bilang aja kalau berubah pikiran.")
		next_step()
		return

	# Tidak ada urusan yang bisa dibantu sekarang.
	if not has_cctv and not cctv_examined:
		await _say("Ada yang bisa dibantu? Saya teknisi di perusahaan ini.")
	else:
		await _say("Ada lagi yang bisa dibantu?")
	next_step()
