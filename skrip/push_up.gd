class_name PushUp
extends BatangWaktu
## Sanksi push-up 20 kali: tekan saat penanda melewati bagian hijau.

const TARGET := 20
const LAMA := 0.85

var u: Utama
var hitungan := 0
var sudah := false


static func jalankan(utama: Utama, teman: Tokoh = null) -> void:
	var p := PushUp.new()
	p.u = utama
	p.pasang(utama.ui)
	await p._mainkan(teman)
	p.queue_free()


func _mainkan(teman: Tokoh) -> void:
	var peserta: Array[Tokoh] = [u.pemain]
	if teman:
		peserta.append(teman)
	for t in peserta:
		t.hadap(t.position + Vector2.RIGHT)
		t.gambar.rotation = PI / 2
	u.ui.aksi.connect(_tekan)
	u.ui.atur_aksi("Naik!")
	while hitungan < TARGET:
		judul = "%d dari %d" % [hitungan, TARGET]
		fase += get_process_delta_time() / LAMA
		if fase >= 1.0:
			fase = 0.0
			sudah = false
		if not u.ui.pemilih.is_null() and fase > 0.7:
			_tekan()
		for t in peserta:
			t.gambar.position.y = -5.0 - 5.0 * sin(fase * PI)
		await get_tree().process_frame
	u.ui.aksi.disconnect(_tekan)
	u.ui.atur_aksi("")
	for t in peserta:
		t.gambar.rotation = 0
		t.gambar.position.y = 0
	Keadaan.ubah("tenaga", -12)


func _tekan() -> void:
	if sudah:
		return
	sudah = true
	if kena():
		hitungan += 1
		pesan = ""
	else:
		pesan = "Kurang pas, ulangi"
