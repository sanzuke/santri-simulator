class_name Utama
extends Node2D
## Dunia permainan: lokasi, pemain, kamera, dan tempat yang bisa didatangi.
## Urutan ceritanya ada di minggu.gd.

signal didatangi(id: String)

const LAJU := 66.0
## Ruangan kecil diperbesar sedikit dan digeser turun supaya tidak tertutup status.
const ZOOM_RUANGAN := 1.15
const TINGGI_STATUS := 26.0
## Saat dialog terbuka, dunia digeser naik supaya tokoh tidak tertutup kotaknya.
const GESER_DIALOG := 70.0

var ui := Antarmuka.new()
var kamera := Camera2D.new()
var lokasi: Lokasi
var minggu: Minggu
var pemain: Tokoh
var pakaian := "pemain-santai"
## Selama benar, pemain tidak bisa berjalan sendiri.
var sibuk := true
## Tempat yang bisa didatangi: {id, di, label, isi}. `isi` adalah kalimat pemain untuk tempat yang bukan tujuan.
var tempat: Array[Dictionary] = []
var tujuan := ""
## Tujuan lain yang sama-sama boleh dipilih selain `tujuan`.
var tujuan_lain: Array = []
## Tulisan tombol aksi selama permainan kecil. Kosong berarti tombol mengikuti tempat terdekat.
var aksi_khusus := ""
## Diisi pengujian: "film" atau "radio". Kosong berarti diacak.
var paksa_malam := ""
## Diisi pengujian: hari pertama yang dimainkan.
var mulai_dari := ""
var _dekat: Dictionary = {}
var _tanda := Sprite2D.new()
var _waktu := 0.0
var _geser := 0.0


func _ready() -> void:
	add_child(ui)
	add_child(kamera)
	_tanda.texture = load("res://assets/gambar/tanda.png")
	_tanda.z_index = 50
	_tanda.modulate = Color(1.6, 1.6, 1.6)
	add_child(_tanda)
	ui.aksi.connect(_tekan_aksi)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--otomatis="):
			var uji: Node = load("res://uji/otomatis.gd").new()
			uji.set("gaya", a.get_slice("=", 1))
			uji.set("utama", self)
			add_child(uji)
	minggu = Minggu.new(self)
	while is_inside_tree():
		await minggu.mulai()


## Pindah lokasi di balik tirai yang sudah tertutup.
func pasang_lokasi(nama: String, waktu: String, di: Vector2) -> void:
	if lokasi:
		remove_child(lokasi)
		lokasi.queue_free()
	tempat.clear()
	tujuan = ""
	tujuan_lain = []
	lokasi = Lokasi.buat(nama, waktu)
	add_child(lokasi)
	Suara.atur_waktu(waktu, nama)
	pemain = Tokoh.buat(pakaian, di, true)
	lokasi.add_child(pemain)
	_atur_kamera()


func pindah(nama: String, waktu: String, di: Vector2, tulisan := "") -> void:
	sibuk = true
	ui.atur_tugas("")
	await ui.tutup_tirai(tulisan)
	pasang_lokasi(nama, waktu, di)
	await ui.buka_tirai(1.3 if tulisan != "" else 0.1)


func tambah(lembar: String, di: Vector2, menghadap := Vector2.DOWN) -> Tokoh:
	var t := Tokoh.buat(lembar, di)
	lokasi.add_child(t)
	t.hadap(di + menghadap)
	return t


func tambah_tempat(id: String, di: Vector2, label: String, isi := "") -> void:
	tempat.append({"id": id, "di": di, "label": label, "isi": isi})


## Memberi tugas dan menunggu sampai pemain menekan tombol di tempatnya.
func datangi(id: String, tugas: String) -> void:
	await datangi_salah_satu([id], tugas)


## Pemain bebas memilih salah satu tempat. Mengembalikan id tempat yang dipilih.
func datangi_salah_satu(id: Array, tugas: String) -> String:
	tujuan_lain = id.duplicate()
	tujuan = tujuan_lain.pop_at(ui.pemilih.call(tugas, id) if id.size() > 1 and not ui.pemilih.is_null() else 0)
	for lain in tujuan_lain:
		_beri_tanda(lain)
	ui.atur_tugas(tugas)
	sibuk = false
	var hasil: String = await didatangi
	sibuk = true
	tujuan = ""
	tujuan_lain = []
	for t in get_tree().get_nodes_in_group("tanda-lain"):
		t.queue_free()
	pemain.diam()
	ui.atur_tugas("")
	ui.atur_aksi("")
	return hasil


func _beri_tanda(id: String) -> void:
	var t := _tanda.duplicate() as Sprite2D
	t.add_to_group("tanda-lain")
	t.position = letak(id) + Vector2(0, -46)
	t.show()
	lokasi.add_child(t)


func jeda(detik: float) -> void:
	await get_tree().create_timer(detik).timeout


func letak_tujuan() -> Vector2:
	return letak(tujuan)


func letak(id: String) -> Vector2:
	for t in tempat:
		if t.id == id:
			return t.di
	return Vector2.INF


func _arah() -> Vector2:
	var papan := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var wasd := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	return (papan + wasd + ui.joystick).limit_length(1.0)


func _physics_process(delta: float) -> void:
	if not pemain:
		return
	if not sibuk:
		pemain.gerak(_arah(), LAJU, delta)
	_atur_kamera()


func _process(delta: float) -> void:
	_waktu += delta
	_geser = lerpf(_geser, GESER_DIALOG if ui.panel.visible else 0.0, minf(1.0, delta * 9.0))
	_dekat = {}
	if not sibuk and pemain:
		var paling := 26.0
		for t in tempat:
			var jarak: float = pemain.position.distance_to(t.di) - (6.0 if _dituju(t.id) else 0.0)
			if (_dituju(t.id) or t.isi != "") and jarak < paling:
				paling = jarak
				_dekat = t
		ui.atur_aksi(aksi_khusus if aksi_khusus != "" else _dekat.get("label", ""))
	var di := letak_tujuan()
	_tanda.visible = di.is_finite() and not sibuk
	if _tanda.visible:
		_tanda.position = (di + Vector2(0, (-20 if tujuan == "pintu" else -46) + roundf(sin(_waktu * 5.0) * 2.0))).round()


func _dituju(id: String) -> bool:
	return id == tujuan or id in tujuan_lain


func _tekan_aksi() -> void:
	if sibuk or _dekat.is_empty():
		return
	if _dituju(_dekat.id):
		didatangi.emit(_dekat.id)
		return
	sibuk = true
	pemain.diam()
	await ui.bicara(pakaian, "senyum", "Kamu", _dekat.isi)
	sibuk = false


func _atur_kamera() -> void:
	var ruangan := lokasi.name != "halaman"
	kamera.zoom = Vector2.ONE * (ZOOM_RUANGAN if ruangan else 1.0)
	var layar := get_viewport_rect().size / kamera.zoom
	var p := pemain.position + Vector2(0, -14)
	for s in 2:
		var setengah := layar[s] / 2.0
		p[s] = lokasi.ukuran[s] / 2.0 if lokasi.ukuran[s] <= layar[s] else clampf(p[s], setengah, lokasi.ukuran[s] - setengah)
	if ruangan:
		p.y -= TINGGI_STATUS / 2.0 / ZOOM_RUANGAN
	kamera.position = (p + Vector2(0, _geser)).round()
