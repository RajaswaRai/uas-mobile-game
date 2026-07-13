extends Node
# MusicManager.gd
# Autoload/singleton — daftarkan di Project Settings > Autoload
# Musik latar yang lanjut mengalun lintas scene (tidak restart kalau
# track-nya sama), dipakai buat lobby/interogasi, dst.

var player: AudioStreamPlayer = AudioStreamPlayer.new()

var current_path: String = ""


func _ready() -> void:
	add_child(player)


# Mainkan musik latar dari path, looping. Kalau track yang sama sudah
# main, tidak diulang dari awal (biar mulus pas pindah scene).
func play_music(path: String) -> void:
	if current_path == path and player.playing:
		return

	current_path = path
	var stream: AudioStream = load(path)
	if stream is AudioStreamMP3:
		stream.loop = true
	player.stream = stream
	player.play()


func stop_music() -> void:
	current_path = ""
	player.stop()
