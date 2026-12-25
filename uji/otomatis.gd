extends Node
## Memainkan satu minggu tanpa orang, untuk memastikan ceritanya bisa ditamatkan.
## godot --path . -- --otomatis=baik    (selalu pilihan pertama: film, bola, ke kota)
## godot --path . -- --otomatis=nakal   (selalu pilihan terakhir: radio, basket, TV di teras; antre sambil melamun, sengaja ketahuan)
## --pulang memilih pulang ke rumah pada Kamis sore. --dari=Senin dan --sampai=Rabu memainkan sebagian minggu.
## Tambahkan --foto=/folder untuk menyimpan tangkapan layar.

var gaya := "baik"
var utama: Utama
var foto := ""
var sampai := "Jumat"
var pulang := false
var _nomor := 0
var _terakhir := ""
var _diam := 0.0
var _posisi := Vector2.ZERO


func _ready() -> void:
	utama.ui.pemilih = _pilih
	utama.paksa_malam = "film" if gaya == "baik" else "radio"
	Engine.time_scale = 1.0 if "--pelan" in OS.get_cmdline_user_args() else 4.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--foto="):
			foto = a.get_slice("=", 1)
		elif a.begins_with("--dari="):
			utama.mulai_dari = a.get_slice("=", 1)
		elif a.begins_with("--sampai="):
			sampai = a.get_slice("=", 1)
		elif a == "--pulang":
			pulang = true
	Keadaan.berkas = "user://uji-%d.json" % OS.get_process_id()
	await utama.ready
	utama.minggu.hari_selesai.connect(_hari_selesai)


func _pilih(isi: String, pilihan: Array) -> int:
	if "Pulang ke rumah." in pilihan:
		return 1 if pulang else 0
	if pilihan.is_empty():
		return 0 if gaya == "baik" else 1
	print("  %s [%s] %s" % [Keadaan.jam(), isi, pilihan[0 if gaya == "baik" else -1]])
	return 0 if gaya == "baik" else pilihan.size() - 1


func _process(_d: float) -> void:
	var u := utama
	var tahap := "%s|%s|%s" % [u.lokasi.name if u.lokasi else "", u.ui.panel.visible, u.ui.teks.text if u.ui.panel.visible else u.ui.tugas.text.left(9)]
	if foto != "" and tahap != _terakhir and not u.ui.tirai.visible:
		_terakhir = tahap
		_nomor += 1
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%03d.png" % [foto, _nomor])


## Simpanan harus bisa dibaca lagi dengan isi yang sama.
func _hari_selesai(hari: String) -> void:
	var catatan := Keadaan.kenangan.duplicate()
	Keadaan.simpan()
	var sebelum := JSON.stringify(Keadaan.ke_kamus())
	Keadaan.pasang(Keadaan.baca_simpanan())
	if JSON.stringify(Keadaan.ke_kamus()) != sebelum:
		printerr("GAGAL: simpanan tidak sama setelah dibaca lagi")
		get_tree().quit(1)
		return
	print("SELESAI %s: %s, uang %d, persediaan %d" % [hari, Keadaan.ukuran, Keadaan.uang, Keadaan.persediaan])
	if hari != sampai:
		return
	print("TAMAT gaya=%s\n- %s" % [gaya, "\n- ".join(catatan)])
	Keadaan.hapus_simpanan()
	get_tree().quit(0)


func _physics_process(delta: float) -> void:
	var u := utama
	if u.sibuk or not u.pemain:
		u.ui.joystick = Vector2.ZERO
		_diam = 0.0
		return
	var ke := u.letak_tujuan()
	var langsung := false
	for anak in u.lokasi.get_children():
		if anak is Sidak:
			ke = Sidak.TUJUAN if gaya == "baik" else anak.penjaga[0].position
		elif anak is Bola:
			ke = anak.position
			langsung = true
			if anak.dibawa:
				ke = Vector2(350, 200) if u.pemain.position.x < 340 else Vector2(400, 182)
				if u.pemain.position.x > 346:
					anak.tendang()
		elif anak is Sprite2D and anak.texture.resource_path.ends_with("debu.png") and not ke.is_finite():
			ke = anak.position
	if not ke.is_finite():
		return
	if u.pemain.position.distance_to(ke) < 12.0 and u.tujuan != "":
		u.ui.joystick = Vector2.ZERO
		u.ui.aksi.emit()
		return
	u.ui.joystick = u.pemain.position.direction_to(ke) if langsung else _arah(ke)
	_diam = _diam + delta if u.pemain.position.distance_to(_posisi) < 0.05 else 0.0
	_posisi = u.pemain.position
	if _diam > 6.0:
		printerr("GAGAL: tersangkut di %s %s menuju %s" % [u.lokasi.name, _posisi, ke])
		get_tree().quit(1)


func _arah(ke: Vector2) -> Vector2:
	var u := utama
	var peta := AStarGrid2D.new()
	peta.region = Rect2i(Vector2i.ZERO, Vector2i(u.lokasi.ukuran / 4.0))
	peta.cell_size = Vector2(4, 4)
	peta.offset = Vector2(2, 2)
	peta.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	peta.update()
	for r in u.lokasi.padat:
		var awal := Vector2i(((r.position - Vector2(7, 2)) / 4.0).floor())
		var akhir := Vector2i(((r.end + Vector2(7, 7)) / 4.0).ceil())
		peta.fill_solid_region(Rect2i(awal, akhir - awal).intersection(peta.region))
	var asal := Vector2i(u.pemain.position / 4.0)
	peta.set_point_solid(asal, false)
	var jalur := peta.get_point_path(asal, Vector2i(ke / 4.0), true)
	if jalur.size() < 2:
		return u.pemain.position.direction_to(ke)
	return u.pemain.position.direction_to(jalur[1])
