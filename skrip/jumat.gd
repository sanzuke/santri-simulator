class_name Jumat
extends Cerita
## Hari libur: malam Jumat, Jumat pagi sampai sore, dan malam terakhir minggu itu.


func malam_jumat() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(20, 0)
	Keadaan.tanda["begadang"] = false
	var film := randf() < 0.5 if u.paksa_malam == "" else u.paksa_malam == "film"
	await _teras("malam", Vector2(144, 184), film, "Malam Jumat, setelah Isya")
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
		Keadaan.catat("Malam Jumat kamu menonton film sebentar di teras.", true)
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
		Keadaan.catat("Malam Jumat kamu mendengarkan cerita horor di radio, lalu tidur.", true)
	else:
		_begadang("Malam Jumat kamu mendengarkan cerita horor di radio sampai habis.")
		await ui.bicara("andi", "sedih", "Andi", "Siapa yang mau menemaniku ke kamar mandi?")


func _begadang(kalimat: String) -> void:
	Keadaan.tanda["begadang"] = true
	Keadaan.ubah("tenaga", -10)
	Keadaan.ubah("hati", 6)
	Keadaan.catat(kalimat, true)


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
	Keadaan.catat("Kamu mengantar makanan dari dapur untuk Ujang yang sakit.", true)
	await ui.bicara("ujang", "sedih", "Ujang", "Makasih, ya. Jaketmu masih kupakai. Piringnya nanti kukembalikan ke dapur." if Keadaan.tanda.get("jaket", false) else "Makasih, ya. Kepalaku masih pusing. Piringnya nanti kukembalikan ke dapur.")


func _bawa_piring() -> void:
	var piring := Sprite2D.new()
	piring.texture = load("res://assets/gambar/piring.png")
	piring.position = Vector2(0, -9)
	u.pemain.add_child(piring)


func bersih_bersih() -> void:
	u.pakaian = "pemain-santai"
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
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(8, 30)
	await _halaman("pagi", Vector2(300, 142), "Jumat pagi di lapangan")
	u.tempat.clear()
	var asep := u.tambah("asep", Vector2(326, 142), Vector2.LEFT)
	u.pemain.hadap(asep.position)
	var p := await ui.pilih("asep", "senyum", "Asep", "Bola atau basket? Yang kalah menimba air!", ["Main bola.", "Main basket."])
	if p == 0:
		await _main_bola(asep)
	else:
		await _main_basket(asep)


## Berakhir di gerbang. Tanda `telat` benar kalau pemain sendiri yang terlambat pulang dari kota.
func siang() -> void:
	u.pakaian = "pemain-santai"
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
		Keadaan.tanda["telat"] = false
		return
	if Keadaan.uang >= 1500:
		Keadaan.bayar(1500)
		Keadaan.persediaan += 2
	else:
		Keadaan.catat("Uangmu tidak cukup untuk belanja, jadi kamu menemani Asep saja.")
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
	Keadaan.tanda["telat"] = true


func sidak() -> void:
	u.pakaian = "pemain-santai"
	var telat: bool = Keadaan.tanda.get("telat", false)
	await _halaman("senja", Vector2(240, 306), "Gerbang pondok, menjelang Magrib")
	u.tempat.clear()
	var asep := u.tambah("asep", Vector2(226, 308), Vector2.RIGHT)
	u.pemain.hadap(asep.position)
	await ui.bicara("asep", "kaget", "Asep", "Lihat, ustadz lagi sidak! Dua orang, bawa senter." if telat else "Untung kamu datang! Ustadz lagi sidak, ada dua orang.")
	await ui.bicara("pemain-santai", "tegas", "Kamu", "Ikuti aku. Jalan di belakang pohon dan jemuran.")
	if await Sidak.jalankan(u, asep):
		Keadaan.ubah("hati", 8)
		Keadaan.catat("Kamu dan Asep lolos dari sidak.", true)
		await ui.bicara("asep", "senyum", "Asep", "Lolos! Jantungku hampir copot.")
		return
	Keadaan.ubah("kepercayaan", -6)
	Keadaan.catat("Kamu dan Asep ketahuan saat sidak, lalu push-up bersama.", true)
	await ui.bicara("ustadz", "tegas", "Ustadz", "Berhenti di situ! Jam berapa ini?")
	await ui.bicara("asep", "sedih", "Asep", "Setengah enam, Ustadz...")
	await ui.bicara("ustadz", "tegas", "Ustadz", "Batasnya jam lima. Push-up dua puluh kali, berdua.")
	await PushUp.jalankan(u, asep)
	Keadaan.ubah("hati", 3)
	await ui.bicara("ustadz", "senyum", "Ustadz", "Lain kali kalau ada masalah di jalan, cerita saja. Sudah, sana siap-siap Magrib.")


func malam() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(21, 0)
	await _kamar("malam", Vector2(144, 180), "Malam, setelah Isya")
	_ujang_di_ranjang()
	u.tambah_tempat("andi", Vector2(214, 164), "Dekati")
	u.tambah("andi", Vector2(224, 160), Vector2.RIGHT)
	await u.datangi("andi", "Ada yang menangis")
	u.pemain.hadap(Vector2(224, 160))
	var p := await ui.pilih("andi", "sedih", "Andi", "Aku... kangen rumah. Kamu jangan cerita ke yang lain, ya.", ["Duduk menemani sampai dia tenang.", "Ajak ke dapur, masak mie instan.", "Tidur saja, besok juga lupa."])
	match p:
		0:
			Keadaan.ubah("hati", 6)
			Keadaan.ubah("kepercayaan", 6)
			Keadaan.catat("Kamu menemani Andi yang rindu rumah.", true)
			await ui.bicara("andi", "senyum", "Andi", "Ternyata bukan cuma aku, ya. Makasih.")
		1:
			Keadaan.ubah("hati", 8)
			Keadaan.ubah("kepercayaan", 4)
			Keadaan.catat("Semangkuk mie instan membuat Andi tersenyum lagi.", true)
			await ui.bicara("andi", "senyum", "Andi", "Mie jam segini? Kamu tahu saja obatnya.")
		2:
			Keadaan.ubah("kepercayaan", -4)
			Keadaan.catat("Kamu tidur, dan Andi menangis sendirian.", true)
			await ui.bicara("andi", "sedih", "Andi", "...Iya. Selamat tidur.")
	await ui.tutup_tirai()
