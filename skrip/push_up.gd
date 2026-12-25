class_name PushUp
extends Control
## Sanksi push-up 20 kali: tekan saat penanda melewati bagian hijau.

const TARGET := 20
const LAMA := 0.85

var u: Utama
var hitungan := 0
var fase := 0.0
var sudah := false
var pesan := ""


static func jalankan(utama: Utama, teman: Tokoh = null) -> void:
	var p := PushUp.new()
	p.u = utama
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	utama.ui.akar.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
		var delta := get_process_delta_time()
		fase += delta / LAMA
		if fase >= 1.0:
			fase = 0.0
			sudah = false
		if not u.ui.pemilih.is_null() and fase > 0.7:
			_tekan()
		for t in peserta:
			t.gambar.position.y = -5.0 - 5.0 * sin(fase * PI)
		queue_redraw()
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
	if fase > 0.55 and fase < 0.95:
		hitungan += 1
		pesan = ""
	else:
		pesan = "Kurang pas, ulangi"


func _draw() -> void:
	var huruf := u.ui._tebal
	var r := Rect2(size.x / 2 - 90, 46, 180, 52)
	draw_rect(r.grow(2), Antarmuka.TINTA)
	draw_rect(r, Antarmuka.KERTAS)
	draw_string(huruf, r.position + Vector2(8, 18), "%d dari %d" % [hitungan, TARGET], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Antarmuka.TINTA)
	draw_string(huruf, r.position + Vector2(0, 18), pesan, HORIZONTAL_ALIGNMENT_RIGHT, 172, 10, Color("8c2f3d"))
	var batang := Rect2(r.position + Vector2(8, 28), Vector2(164, 14))
	draw_rect(batang, Color("cfc7b8"))
	draw_rect(Rect2(batang.position + Vector2(164 * 0.55, 0), Vector2(164 * 0.4, 14)), Color("4c9a6a"))
	draw_rect(Rect2(batang.position + Vector2(164 * fase - 2, -3), Vector2(4, 20)), Antarmuka.TINTA)
