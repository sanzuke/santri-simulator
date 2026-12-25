class_name Sehari
extends RefCounted
## Cerita dari malam Jumat sampai Jumat malam.

const SUBUH := 4 * 60 + 40
const KATA := [
	["كِتَابٌ", ["Buku", "Pintu", "Air"], 0],
	["بَابٌ", ["Rumah", "Pintu", "Pena"], 1],
	["قَلَمٌ", ["Kursi", "Buku", "Pena"], 2],
]

var u: Utama
var ui: Antarmuka
var begadang := false


func _init(utama: Utama) -> void:
	u = utama
	ui = utama.ui


func mulai() -> void:
	await malam_jumat()
	await bangun()
	await antre()
	await subuh()
	await sarapan()
	await bersih_bersih()
	await olahraga()
	var telat := await siang()
	await sidak(telat)
	await malam()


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
	u.tambah_tempat("dapur", Vector2(522, 108), "Masuk", "Dapur. Semua santri makan di sini, bukan di asrama.")


func _teras(waktu: String, di: Vector2, ramai: bool, tulisan := "") -> void:
	await u.pindah("teras", waktu, di, tulisan)
	if not ramai:
		return
	u.lokasi.add_child(CahayaTV.new())
	var lembar := ["andi", "ketua-santai", "ujang", "asep", "ketua", "pemain", "ujang", "andi", "ketua-santai"]
	if waktu != "malam":
		lembar[2] = "asep"  # Ujang sedang sakit
		lembar[6] = "ketua-santai"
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


func malam_jumat() -> void:
	begadang = false
	var film := randf() < 0.5 if u.paksa_malam == "" else u.paksa_malam == "film"
	await _teras("malam", Vector2(144, 184), film, "Pondok di tengah sawah, Garut 1997\nMalam Jumat, setelah Isya")
	await ui.bicara("", "", "", "Geser jari atau pakai tombol panah untuk berjalan. Tekan tombol kuning untuk beraksi.")
	if film:
		await _film()
	else:
		await _radio()


func _film() -> void:
	u.tambah("rizal", Vector2(172, 158), Vector2.UP).duduk()
	u.tambah_tempat("duduk", Vector2(144, 160), "Duduk")
	await u.datangi("duduk", "Cari tempat di depan TV")
	u.pemain.hadap(Vector2(144, 20))
	u.pemain.duduk()
	await ui.bicara("rizal", "senyum", "Rizal", "Sini, sini! Filmnya baru mulai. Satu pondok kumpul semua di teras.")
	var p := await ui.pilih("rizal", "senyum", "Rizal", "Nonton sampai habis, kan? Besok libur, kok.", ["Sebentar saja, besok harus bangun Subuh.", "Sampai habis!"])
	if p == 0:
		Keadaan.ubah("tenaga", 4)
		Keadaan.ubah("hati", 2)
		Keadaan.catat("Malam Jumat kamu menonton film sebentar di teras.")
	else:
		_begadang("Malam Jumat kamu menonton film di teras sampai habis.")
		await ui.bicara("rizal", "kaget", "Rizal", "Sudah selesai? Yah, padahal lagi seru-serunya.")


func _radio() -> void:
	var rizal := u.tambah("rizal", Vector2(144, 140))
	await ui.bicara("rizal", "sedih", "Rizal", "TV-nya mati, malam ini tidak ada film. Ke kamar saja, ada cerita horor di radio.")
	u.lokasi.remove_child(rizal)
	rizal.queue_free()
	await _halaman("malam", Vector2(239, 112))
	await u.datangi("asrama", "Kembali ke kamar")
	await _kamar("malam", Vector2(116, 146))
	u.pemain.hadap(Vector2(170, 146))
	u.pemain.duduk()
	u.tambah("rizal", Vector2(174, 146), Vector2.LEFT).duduk()
	u.tambah("asep", Vector2(128, 114)).duduk()
	u.tambah("andi", Vector2(160, 114)).duduk()
	_benda("radio", Vector2(145, 140))
	await ui.bicara("rizal", "tegas", "Rizal", "Sst! Kecilkan suaranya. Siaran dari Bandung sudah mulai.")
	await ui.bicara("", "", "Radio", "Malam itu, penjaga sekolah mendengar langkah kaki di lorong. Padahal semua pintu sudah ia kunci.")
	await ui.bicara("", "", "Radio", "Langkah itu makin dekat, lalu berhenti tepat di depan pintunya.")
	await ui.bicara("andi", "kaget", "Andi", "Eh, itu suara apa di jendela?")
	await ui.bicara("ketua", "tegas", "Ketua ruangan", "Ini aku! Suaranya kedengaran sampai luar. Jangan malam-malam.")
	var p := await ui.pilih("asep", "kaget", "Asep", "Jantungku mau copot! Lanjut atau tidak?", ["Matikan, kita tidur.", "Dengarkan sampai habis."])
	if p == 0:
		Keadaan.ubah("tenaga", 4)
		Keadaan.ubah("hati", 2)
		Keadaan.catat("Malam Jumat kamu mendengarkan cerita horor di radio, lalu tidur.")
	else:
		_begadang("Malam Jumat kamu mendengarkan cerita horor di radio sampai habis.")
		await ui.bicara("andi", "sedih", "Andi", "Siapa yang mau menemaniku ke kamar mandi?")


func _begadang(kalimat: String) -> void:
	begadang = true
	Keadaan.ubah("tenaga", -10)
	Keadaan.ubah("hati", 6)
	Keadaan.catat(kalimat)


func bangun() -> void:
	await _kamar("subuh", Vector2(66, 150), "Jumat, sebelum Subuh")
	Keadaan.atur_jam(4, 14 if begadang else 10, "Jumat")
	var ketua := u.tambah("ketua", Vector2(92, 150), Vector2.LEFT)
	u.pemain.hadap(ketua.position)
	await ui.bicara("ketua", "tegas", "Ketua ruangan", "Bangun, bangun! Sebentar lagi Subuh. Antrean kamar mandi sudah panjang!")
	var p := await ui.pilih("pemain-santai", "sedih", "Kamu", "Semalam tidur terlalu larut. Mata berat sekali." if begadang else "Mata masih berat sekali.", ["Langsung bangun.", "Lima menit lagi..."])
	if p == 0:
		Keadaan.ubah("tenaga", -4)
	else:
		Keadaan.ubah("tenaga", 5)
		await ui.tutup_tirai("Ternyata lebih dari lima menit")
		Keadaan.tambah_menit(9)
		await ui.buka_tirai(1.0)
		await ui.bicara("ketua", "tegas", "Ketua ruangan", "Masih tidur juga? Ayo, nanti kamu telat berjamaah!")
	await u.datangi("pintu", "Keluar dari kamar")
	await _halaman("subuh", Vector2(104, 112))
	await u.datangi("kamar mandi", "Pergi ke kamar mandi")


func antre() -> void:
	await u.pindah("kamar-mandi", "subuh", Vector2(144, 196))
	await Antre.new(u).mainkan()
	u.pakaian = "pemain"


func subuh() -> void:
	await _halaman("subuh", Vector2(71, 246))
	var telat := Keadaan.menit > SUBUH
	await u.datangi("masjid", "Subuh mulai, cepat!" if telat else "Berangkat ke masjid")
	await u.pindah("masjid", "subuh", Vector2(144, 190), "Shalat Subuh berjamaah")
	Keadaan.atur_jam(5, 5)
	var ustadz := u.tambah("ustadz", Vector2(144, 84))
	u.tambah("rizal", Vector2(110, 120), Vector2.UP)
	u.tambah("andi", Vector2(180, 120), Vector2.UP)
	if telat:
		Keadaan.catat("Kamu terlambat shalat Subuh berjamaah dan disuruh push-up.")
		var asep := u.tambah("asep", Vector2(176, 176), Vector2.UP)
		await ustadz.jalan_ke(Vector2(144, 150))
		await ui.bicara("ustadz", "tegas", "Ustadz", "Kalian masbuk lagi. Tahu sendiri, kan? Push-up dua puluh kali.")
		u.pemain.position = Vector2(130, 180)
		await PushUp.jalankan(u, asep)
		await ui.bicara("ustadz", "senyum", "Ustadz", "Bagus. Besok bangunnya lebih awal, ya. Sekarang duduk, kita belajar.")
		Keadaan.ubah("kepercayaan", -4)
	else:
		Keadaan.catat("Kamu tiba di masjid sebelum Subuh berjamaah dimulai.")
		Keadaan.ubah("kepercayaan", 4)
		await u.pemain.jalan_ke(Vector2(144, 124))
		await ui.bicara("ustadz", "senyum", "Ustadz", "Semua sudah rapi. Kita belajar kosakata dulu sebelum sarapan.")
	var benar := 0
	for k in KATA:
		if await ui.tanya_kata(k[0], k[1]) == k[2]:
			benar += 1
			Keadaan.ubah("ilmu", 3)
			await ui.bicara("ustadz", "senyum", "Ustadz", "Betul!")
		else:
			await ui.bicara("ustadz", "kaget", "Ustadz", "Belum tepat. Artinya %s." % k[1][k[2]].to_lower())
	Keadaan.catat("Kamu menjawab %d dari %d kosakata Arab dengan benar." % [benar, KATA.size()])


func sarapan() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(6, 0)
	await _halaman("pagi", Vector2(360, 114))
	await u.datangi("dapur", "Sarapan di dapur")
	await u.pindah("dapur", "pagi", Vector2(116, 114))
	for t in [["ketua-santai", Vector2(34, 112), Vector2.RIGHT], ["andi", Vector2(78, 112), Vector2.LEFT], ["ketua", Vector2(212, 170), Vector2.RIGHT],
			["pemain", Vector2(254, 170), Vector2.LEFT], ["andi", Vector2(56, 152), Vector2.DOWN]]:
		u.tambah(t[0], t[1], t[2]).duduk()
	for di in [Vector2(56, 112), Vector2(233, 168), Vector2(56, 170)]:
		_benda("nampan", di)
	_benda("nampan", Vector2(144, 114))
	u.tambah("rizal", Vector2(172, 114), Vector2.LEFT).duduk()
	u.tambah("asep", Vector2(144, 98)).duduk()
	u.pemain.hadap(Vector2(172, 114))
	u.pemain.duduk()
	await ui.bicara("rizal", "senyum", "Rizal", "Piringnya habis. Kita bertiga pakai tutup panci ini saja!")
	var p := await ui.pilih("asep", "senyum", "Asep", "Tempenya tinggal satu, nih.", ["Bagi tiga saja.", "Buat Rizal, dia belum makan dari semalam.", "Ambil cepat-cepat!"])
	Keadaan.ubah("tenaga", 15)
	match p:
		0:
			Keadaan.ubah("hati", 6)
			Keadaan.catat("Satu tempe dibagi bertiga dari tutup panci.")
			await ui.bicara("rizal", "senyum", "Rizal", "Kecil-kecil, tapi kok lebih enak, ya?")
		1:
			Keadaan.ubah("hati", 5)
			Keadaan.ubah("kepercayaan", 5)
			Keadaan.catat("Kamu memberikan tempe terakhir untuk Rizal.")
			await ui.bicara("rizal", "kaget", "Rizal", "Serius? Nanti siang aku yang ambilkan nasi buatmu.")
		2:
			Keadaan.ubah("kepercayaan", -4)
			Keadaan.catat("Kamu menyambar tempe terakhir.")
			await ui.bicara("asep", "kaget", "Asep", "Cepat sekali tangannya! Awas, besok kubalas.")
	await _antar_makanan()


func _antar_makanan() -> void:
	var p := await ui.pilih("ketua-santai", "sedih", "Ketua ruangan", "Ujang demam di kamar. Makan memang harus di dapur, tapi untuk yang sakit boleh diantar. Siapa yang mau?", ["Aku yang antar.", "Yang lain saja, aku mau istirahat."])
	if p == 1:
		Keadaan.ubah("tenaga", 3)
		Keadaan.ubah("kepercayaan", -2)
		Keadaan.catat("Ketua ruangan yang mengantar makanan untuk Ujang.")
		return
	await _halaman("pagi", Vector2(522, 112))
	_bawa_piring()
	await u.datangi("asrama", "Antar makanan untuk Ujang")
	await _kamar("pagi", Vector2(144, 188))
	_ujang_di_ranjang()
	_bawa_piring()
	u.tambah_tempat("ujang", Vector2(60, 156), "Beri")
	await u.datangi("ujang", "Beri makanan kepada Ujang")
	u.pemain.hadap(Vector2(30, 156))
	Keadaan.ubah("hati", 4)
	Keadaan.ubah("kepercayaan", 5)
	Keadaan.catat("Kamu mengantar makanan dari dapur untuk Ujang yang sakit.")
	await ui.bicara("ujang", "sedih", "Ujang", "Makasih, ya. Kepalaku masih pusing. Piringnya nanti kukembalikan ke dapur.")


func _bawa_piring() -> void:
	var piring := Sprite2D.new()
	piring.texture = load("res://assets/gambar/piring.png")
	piring.position = Vector2(0, -9)
	u.pemain.add_child(piring)


func bersih_bersih() -> void:
	Keadaan.atur_jam(7, 0)
	await _kamar("pagi", Vector2(144, 170), "Jumat bersih-bersih")
	_ujang_di_ranjang()
	u.tambah("ketua-santai", Vector2(200, 100))
	u.tambah("andi", Vector2(224, 160), Vector2.LEFT)
	await ui.bicara("ketua-santai", "tegas", "Ketua ruangan", "Sapu semua debunya! Kalau selesai cepat, kita bebas sampai sore.")
	var debu: Array[Sprite2D] = []
	for di in [Vector2(74, 100), Vector2(100, 88), Vector2(196, 172), Vector2(222, 112), Vector2(84, 148), Vector2(176, 188), Vector2(112, 180), Vector2(204, 142)]:
		var d := Sprite2D.new()
		d.texture = load("res://assets/gambar/debu.png")
		d.position = di
		u.lokasi.add_child(d)
		debu.append(d)
	var jumlah := debu.size()
	var sisa := 25.0
	u.sibuk = false
	while not debu.is_empty() and sisa > 0.0:
		sisa -= u.get_process_delta_time()
		ui.atur_tugas("Debu %d dari %d, sisa %d detik" % [jumlah - debu.size(), jumlah, ceili(sisa)])
		for d in debu.duplicate():
			if u.pemain.position.distance_to(d.position) < 13.0:
				debu.erase(d)
				d.queue_free()
		await u.get_tree().process_frame
	u.sibuk = true
	u.pemain.diam()
	ui.atur_tugas("")
	Keadaan.ubah("tenaga", -6)
	if debu.is_empty():
		Keadaan.ubah("kepercayaan", 4)
		Keadaan.catat("Kamar bersih sebelum waktunya habis.")
		await ui.bicara("ketua-santai", "senyum", "Ketua ruangan", "Nah, begini baru kamar! Sana, nikmati hari Jumatnya.")
	else:
		await ui.bicara("ketua-santai", "tegas", "Ketua ruangan", "Masih ada debu di pojok. Ya sudah, sisanya kita sapu bareng.")


func olahraga() -> void:
	Keadaan.atur_jam(8, 30)
	await _halaman("pagi", Vector2(300, 142), "Jumat pagi di lapangan")
	u.tempat.clear()
	var asep := u.tambah("asep", Vector2(326, 142), Vector2.LEFT)
	u.pemain.hadap(asep.position)
	var p := await ui.pilih("asep", "senyum", "Asep", "Bola atau basket? Yang kalah menimba air!", ["Main bola.", "Main basket."])
	if p == 0:
		asep.queue_free()
		u.pemain.position = Vector2(270, 200)
		await ui.bicara("", "", "", "Dekati bola untuk menggiringnya. Tekan Tendang untuk menembak ke gawang kanan.")
		var skor := await Bola.jalankan(u)
		var hasil := "menang" if skor.x > skor.y else ("kalah" if skor.x < skor.y else "seri")
		Keadaan.catat("Main bola di lapangan: %s %d lawan %d." % [hasil, skor.x, skor.y])
		await ui.bicara("asep", "kaget" if hasil == "menang" else "senyum", "Asep", {"menang": "Curang! Kiperku kelilipan debu.", "kalah": "Nah, ember timbanya di sana, ya!", "seri": "Seri! Berarti kita menimba berdua."}[hasil])
	else:
		await ui.tutup_tirai()
		asep.position = Vector2(566, 214)
		u.pemain.position = Vector2(517, 214)
		var ring := _benda("ring", Basket.RING)
		ring.offset = Vector2(0, -28)
		await ui.buka_tirai()
		await ui.bicara("", "", "", "Tekan Lempar saat penanda ada di bagian hijau. Kamu punya lima lemparan.")
		var masuk := await Basket.jalankan(u)
		Keadaan.catat("Main basket: %d dari %d lemparan masuk." % [masuk, Basket.LEMPARAN])
		await ui.bicara("asep", "kaget" if masuk >= 3 else "senyum", "Asep", "Tanganmu pakai lem, ya?" if masuk >= 3 else "Ring-nya memang pelit. Besok coba lagi!")
	Keadaan.ubah("tenaga", -10)
	Keadaan.ubah("hati", 7)


## Mengembalikan benar kalau pemain sendiri yang terlambat pulang dari kota.
func siang() -> bool:
	Keadaan.atur_jam(13, 0)
	await _kamar("pagi", Vector2(110, 170), "Bebas sampai pukul 17.00")
	_ujang_di_ranjang()
	u.tambah("asep", Vector2(140, 170), Vector2.LEFT)
	u.pemain.hadap(Vector2(140, 170))
	var p := await ui.pilih("asep", "senyum", "Asep", "Aku mau ke kota, beli sampo sama mie instan. Ikut?", ["Ikut ke kota.", "Di pondok saja, nonton TV di teras."])
	if p == 1:
		Keadaan.ubah("hati", 5)
		await _teras("sore", Vector2(144, 160), true, "Di teras, satu pondok berebut memilih acara")
		Keadaan.atur_jam(17, 25)
		var rizal := u.tambah("rizal", Vector2(174, 160), Vector2.LEFT)
		u.pemain.hadap(rizal.position)
		await ui.bicara("rizal", "kaget", "Rizal", "Sudah lewat jam lima, Asep belum pulang! Ustadz sudah mulai keliling.")
		await ui.bicara("pemain-santai", "tegas", "Kamu", "Aku jemput ke gerbang. Jangan bilang siapa-siapa dulu.")
		Keadaan.catat("Kamu menonton TV di teras, lalu menjemput Asep di gerbang.")
		return false
	Keadaan.bayar(1500)
	Keadaan.persediaan += 2
	Keadaan.ubah("hati", 4)
	Keadaan.atur_jam(16, 20)
	await ui.tutup_tirai("Di kota")
	await ui.buka_tirai(1.0)
	var q := await ui.pilih("asep", "senyum", "Asep", "Sudah jam empat lewat dua puluh. Lihat toko kaset sebentar, yuk?", ["Pulang sekarang, nanti telat.", "Boleh, sebentar saja."])
	if q == 0:
		await ui.bicara("asep", "kaget", "Asep", "Eh, angkotnya penuh semua! Kita terpaksa jalan kaki.")
		Keadaan.catat("Kamu mau pulang tepat waktu, tetapi angkotnya penuh.")
	else:
		Keadaan.ubah("hati", 3)
		Keadaan.catat("Kamu keasyikan di toko kaset sampai lupa waktu.")
	Keadaan.atur_jam(17, 25)
	return true


func sidak(telat: bool) -> void:
	await _halaman("senja", Vector2(240, 306), "Gerbang pondok, menjelang Magrib")
	u.tempat.clear()
	var asep := u.tambah("asep", Vector2(226, 308), Vector2.RIGHT)
	u.pemain.hadap(asep.position)
	await ui.bicara("asep", "kaget", "Asep", "Lihat, ustadz lagi sidak! Dua orang, bawa senter." if telat else "Untung kamu datang! Ustadz lagi sidak, ada dua orang.")
	await ui.bicara("pemain-santai", "tegas", "Kamu", "Ikuti aku. Jalan di belakang pohon dan jemuran.")
	if await Sidak.jalankan(u, asep):
		Keadaan.ubah("hati", 8)
		Keadaan.catat("Kamu dan Asep lolos dari sidak.")
		await ui.bicara("asep", "senyum", "Asep", "Lolos! Jantungku hampir copot.")
		return
	Keadaan.ubah("kepercayaan", -6)
	Keadaan.catat("Kamu dan Asep ketahuan saat sidak, lalu push-up bersama.")
	await ui.bicara("ustadz", "tegas", "Ustadz", "Berhenti di situ! Jam berapa ini?")
	await ui.bicara("asep", "sedih", "Asep", "Setengah enam, Ustadz...")
	await ui.bicara("ustadz", "tegas", "Ustadz", "Batasnya jam lima. Push-up dua puluh kali, berdua.")
	await PushUp.jalankan(u, asep)
	Keadaan.ubah("hati", 3)
	await ui.bicara("ustadz", "senyum", "Ustadz", "Lain kali kalau ada masalah di jalan, cerita saja. Sudah, sana siap-siap Magrib.")


func malam() -> void:
	Keadaan.atur_jam(21, 0)
	await _kamar("malam", Vector2(144, 180), "Malam, setelah Isya")
	_ujang_di_ranjang()
	u.tambah_tempat("andi", Vector2(214, 164), "Dekati")
	u.tambah("andi", Vector2(224, 160), Vector2.RIGHT)
	await u.datangi("andi", "Ada yang menangis pelan di pojok")
	u.pemain.hadap(Vector2(224, 160))
	var p := await ui.pilih("andi", "sedih", "Andi", "Aku... kangen rumah. Kamu jangan cerita ke yang lain, ya.", ["Duduk menemani sampai dia tenang.", "Ajak ke dapur, masak mie instan.", "Tidur saja, besok juga lupa."])
	match p:
		0:
			Keadaan.ubah("hati", 6)
			Keadaan.ubah("kepercayaan", 6)
			Keadaan.catat("Kamu menemani Andi yang rindu rumah.")
			await ui.bicara("andi", "senyum", "Andi", "Ternyata bukan cuma aku, ya. Makasih.")
		1:
			Keadaan.ubah("hati", 8)
			Keadaan.ubah("kepercayaan", 4)
			Keadaan.catat("Semangkuk mie instan membuat Andi tersenyum lagi.")
			await ui.bicara("andi", "senyum", "Andi", "Mie jam segini? Kamu tahu saja obatnya.")
		2:
			Keadaan.ubah("kepercayaan", -4)
			Keadaan.catat("Kamu tidur, dan Andi menangis sendirian.")
			await ui.bicara("andi", "sedih", "Andi", "...Iya. Selamat tidur.")
	await ui.tutup_tirai()
	Keadaan.catat("Tenaga %d, hati %d, ilmu %d, kepercayaan %d, sisa uang Rp%d." % [Keadaan.ukuran.tenaga, Keadaan.ukuran.hati, Keadaan.ukuran.ilmu, Keadaan.ukuran.kepercayaan, Keadaan.uang])
	await ui.ringkasan(Keadaan.catatan)
