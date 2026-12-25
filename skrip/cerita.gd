class_name Cerita
extends RefCounted
## Dasar semua adegan: memasang tempat, orang, dan benda yang dipakai berulang.

var u: Utama
var ui: Antarmuka


func _init(utama: Utama) -> void:
	u = utama
	ui = utama.ui


func _kamar(waktu: String, di: Vector2, tulisan := "") -> void:
	await u.pindah("kamar", waktu, di, tulisan)
	u.tambah_tempat("lemari", Vector2(56, 78), "Lihat", "Lemariku yang paling kiri. Gemboknya jangan lupa dikunci.")
	u.tambah_tempat("jendela", Vector2(144, 76), "Lihat", "Dari sini kelihatan sawah sampai ke kaki gunung.")
	u.tambah_tempat("koper", Vector2(66, 188), "Lihat", "Koper dari rumah. Baunya masih seperti lemari Ibu.")
	u.tambah_tempat("pintu", Vector2(144, 194), "Keluar")


func _halaman(waktu: String, di: Vector2, tulisan := "") -> void:
	await u.pindah("halaman", waktu, di, tulisan)
	u.tambah_tempat("asrama", Vector2(104, 104), "Masuk", "Asrama putra. Kamarku di sebelah kiri.")
	u.tambah_tempat("masjid", Vector2(360, 112), "Masuk", "Masjid pondok. Bedugnya terdengar sampai ke sawah.")
	u.tambah_tempat("kamar mandi", Vector2(71, 242), "Masuk", "Kamar mandi. Hampir selalu ada antreannya.")
	u.tambah_tempat("jemuran", Vector2(272, 132), "Lihat", "Jemuran kami. Kaus kaki sering tertukar di sini.")
	u.tambah_tempat("teras", Vector2(239, 106), "Masuk", "Teras pondok. TV-nya satu, ditonton semua santri.")
	u.tambah_tempat("gerbang", Vector2(240, 262), "Gerbang", "Sekolahnya di sebelah pondok. Pukul lima sore gerbang ini ditutup.")
	u.tambah_tempat("koperasi", Vector2(334, 250), "Belanja", "Koperasi santri. Bukanya cuma waktu istirahat.")
	u.tambah_tempat("dapur", Vector2(522, 108), "Masuk", "Dapur. Semua santri makan di sini, bukan di asrama.")


func _teras(waktu: String, di: Vector2, ramai: bool, tulisan := "") -> void:
	await u.pindah("teras", waktu, di, tulisan)
	if not ramai:
		return
	u.lokasi.add_child(CahayaTV.new())
	var lembar := ["andi", "ketua-santai", "pemain", "asep", "ketua", "pemain", "andi", "ketua", "ketua-santai"]
	for i in lembar.size():
		u.tambah(lembar[i], Vector2(64 + (i % 5) * 38 + (i / 5) * 18, 104 + (i / 5) * 24), Vector2.UP).duduk()


## Ujang sakit seharian, jadi ia selalu ada di ranjangnya.
func _ujang_di_ranjang() -> void:
	var ujang := u.tambah("ujang", Vector2(30, 176))
	ujang.duduk()


func _benda(nama: String, di: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/gambar/%s.png" % nama)
	s.position = di
	u.lokasi.add_child(s)
	return s


## Lapangan bola di halaman pondok. `asep` adalah tokoh yang mengajak bermain.
func _main_bola(asep: Tokoh) -> void:
	asep.queue_free()
	u.pemain.position = Vector2(270, 200)
	if not Keadaan.tanda.has("tahu_bola"):
		Keadaan.tanda["tahu_bola"] = true
		await ui.bicara("", "", "", "Dekati bola untuk menggiringnya. Tekan Tendang untuk menembak ke gawang kanan.")
	var skor := await Bola.jalankan(u)
	var hasil := "menang" if skor.x > skor.y else ("kalah" if skor.x < skor.y else "seri")
	Keadaan.catat("Main bola di lapangan: %s %d lawan %d." % [hasil, skor.x, skor.y])
	await ui.bicara("asep", "kaget" if hasil == "menang" else "senyum", "Asep", {"menang": "Curang! Kiperku kelilipan debu.", "kalah": "Nah, ember timbanya di sana, ya!", "seri": "Seri! Berarti kita menimba berdua."}[hasil])
	_selesai_olahraga()


func _main_basket(asep: Tokoh) -> void:
	await ui.tutup_tirai()
	asep.position = Vector2(566, 214)
	u.pemain.position = Vector2(517, 214)
	var ring := _benda("ring", Basket.RING)
	ring.offset = Vector2(0, -28)
	await ui.buka_tirai()
	if not Keadaan.tanda.has("tahu_basket"):
		Keadaan.tanda["tahu_basket"] = true
		await ui.bicara("", "", "", "Tekan Lempar saat penanda ada di bagian hijau. Kamu punya lima lemparan.")
	var masuk := await Basket.jalankan(u)
	Keadaan.catat("Main basket: %d dari %d lemparan masuk." % [masuk, Basket.LEMPARAN])
	await ui.bicara("asep", "kaget" if masuk >= 3 else "senyum", "Asep", "Tanganmu pakai lem, ya?" if masuk >= 3 else "Ring-nya memang pelit. Besok coba lagi!")
	_selesai_olahraga()


func _selesai_olahraga() -> void:
	Keadaan.ubah("tenaga", -10)
	Keadaan.ubah("hati", 7)
