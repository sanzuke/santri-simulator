class_name Kejadian
extends Cerita
## Kejadian yang hanya muncul sekali dalam minggu pertama.


func baiat() -> void:
	u.pakaian = "pemain"
	Keadaan.atur_jam(6, 30)
	Keadaan.ubah("tenaga", 12)
	await _halaman("pagi", Vector2(522, 112), "Sabtu pagi, Baiat di lapangan")
	u.tambah("ustadz", Vector2(256, 164))
	var kawan := ["andi", "ketua", "pemain", "rizal", "pemain", "ketua", "andi", "pemain", "asep", "ujang", "pemain"]
	var i := 0
	for baris in 2:
		for kolom in 6:
			if baris == 1 and kolom == 2:
				continue
			u.tambah(kawan[i], Vector2(206 + kolom * 20, 196 + baris * 26), Vector2.UP)
			i += 1
	u.tambah_tempat("barisan", Vector2(246, 222), "Berbaris")
	await u.datangi("barisan", "Isi barisan yang kosong")
	u.pemain.position = Vector2(246, 222)
	u.pemain.hadap(Vector2(246, 0))
	await ui.bicara("ustadz", "tegas", "Ustadz", "Rapikan barisan. Minggu baru dimulai, kita ingat lagi untuk apa kita di sini.")
	var p := await ui.pilih("asep", "senyum", "Asep", "Sst, lihat, peci ketua ruangan miring. Lucu, ya?", ["Diam, lalu ikut membaca janji.", "Menahan tawa bersama Asep."])
	await ui.bicara("", "", "", "Santri putra dan santri putri di lapangan sebelah membaca janji santri bersama-sama.")
	if p == 0:
		Keadaan.ubah("kepercayaan", 4)
		Keadaan.ubah("hati", 2)
		Keadaan.catat("Baiat pertamamu. Suara satu pondok terdengar sampai ke sawah.", true)
		await ui.bicara("ustadz", "senyum", "Ustadz", "Bagus. Bubar dengan tertib, lalu masuk kelas.")
	else:
		Keadaan.ubah("kepercayaan", -4)
		Keadaan.ubah("hati", 4)
		Keadaan.catat("Kamu dan Asep menahan tawa saat Baiat, dan ustadz melihatnya.", true)
		await ui.bicara("ustadz", "tegas", "Ustadz", "Dua orang di barisan belakang, minggu depan berdiri di depan, ya.")


func surat() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(19, 40)
	await _kamar("malam", Vector2(144, 180), "Belajar malam, setelah Isya")
	u.tambah("andi", Vector2(160, 120)).duduk()
	u.tambah("rizal", Vector2(128, 120)).duduk()
	u.tambah_tempat("meja", Vector2(234, 78), "Tulis")
	await ui.bicara("rizal", "senyum", "Rizal", "Besok ada yang ke kantor pos. Kalau mau kirim surat ke rumah, tulis malam ini.")
	await u.datangi("meja", "Tulis surat di meja belajar")
	u.pemain.hadap(Vector2(250, 0))
	_benda("surat", Vector2(250, 56))
	var p := await ui.pilih("pemain-santai", "sedih", "Suratmu", "Ibu dan Bapak, ini hari pertamaku sekolah di pondok...", ["\"Aku betah. Jangan khawatir, ya.\"", "\"Aku kangen masakan Ibu.\"", "\"Uang jajanku tinggal sedikit.\""])
	Keadaan.tanda["surat"] = p
	Keadaan.ubah("hati", [2, 5, 1][p])
	Keadaan.catat("Kamu menulis surat pertama untuk rumah.", true)
	await ui.bicara("pemain-santai", "senyum", "Kamu", ["Mudah-mudahan Ibu tidak khawatir.", "Setelah ditulis, rasanya lebih lega.", "Semoga Bapak tidak marah."][p])


func suara_sawah() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(20, 30)
	await _kamar("malam", Vector2(66, 170), "Malam, lampu sudah dimatikan")
	var andi := u.tambah("andi", Vector2(108, 170), Vector2.LEFT)
	u.pemain.hadap(andi.position)
	await ui.bicara("andi", "kaget", "Andi", "Kamu dengar tidak? Ada suara kecipak air dari arah sawah. Makin dekat...")
	var p := await ui.pilih("andi", "kaget", "Andi", "Itu apa, ya? Jangan-jangan...", ["Lihat dari jendela.", "Tarik selimut, pura-pura tidur."])
	if p == 1:
		Keadaan.ubah("hati", -3)
		Keadaan.catat("Ada suara dari sawah, dan kamu bersembunyi di balik selimut.", true)
		await ui.bicara("ketua-santai", "senyum", "Ketua ruangan", "Kalian kenapa? Itu cuma orang mencari belut. Sudah, tidur.")
		return
	await u.datangi("jendela", "Lihat dari jendela")
	u.pemain.hadap(Vector2(144, 0))
	andi.jalan_ke(Vector2(166, 78))
	await ui.bicara("pemain-santai", "kaget", "Kamu", "Ada cahaya kecil di tengah sawah. Bergerak pelan, berhenti, lalu bergerak lagi.")
	await ui.bicara("ketua-santai", "senyum", "Ketua ruangan", "Itu bapak-bapak mencari belut pakai obor. Tiap malam juga ada.")
	Keadaan.ubah("hati", 5)
	Keadaan.catat("Suara misterius dari sawah ternyata orang yang mencari belut.", true)
	await ui.bicara("andi", "senyum", "Andi", "Untung kamu berani lihat. Kalau tidak, aku tidak tidur semalaman.")


func mati_lampu() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(19, 50)
	await _kamar("malam", Vector2(116, 146), "Belajar malam, setelah Isya")
	u.pemain.hadap(Vector2(170, 146))
	u.pemain.duduk()
	u.tambah("rizal", Vector2(174, 146), Vector2.LEFT).duduk()
	u.tambah("asep", Vector2(128, 114)).duduk()
	u.tambah("andi", Vector2(160, 114)).duduk()
	await ui.bicara("rizal", "senyum", "Rizal", "Nomor tiga sudah belum? Aku dapatnya...")
	var cahaya: CanvasModulate = u.lokasi.find_children("*", "CanvasModulate", true, false)[0]
	cahaya.color = Color("2c3052")
	await ui.bicara("asep", "kaget", "Asep", "Yaaah! Mati lampu!")
	_benda("lilin", Vector2(145, 140))
	u.lokasi.add_child(_cahaya_lilin(Vector2(145, 132)))
	var p := await ui.pilih("rizal", "senyum", "Rizal", "Aku punya satu lilin. Mau dipakai untuk apa?", ["Lanjut belajar berempat.", "Bergantian bercerita.", "Tidur saja."])
	Keadaan.ubah("ilmu", [5, 0, 0][p])
	Keadaan.ubah("hati", [3, 8, 0][p])
	Keadaan.ubah("tenaga", [-3, 0, 6][p])
	Keadaan.catat(["Lampu mati, dan kalian belajar berempat dengan satu lilin.", "Lampu mati, dan kalian bergantian bercerita di dekat lilin.", "Lampu mati, jadi kamu tidur lebih awal."][p], true)
	await ui.bicara("asep", "senyum", "Asep", ["Hidungku hampir kena lilin, tapi aku jadi paham.", "Cerita kambing masuk kelas itu benar, lho. Tanya saja kakak kelas!", "Eh, tunggu, jangan ditiup dulu lilinnya!"][p])


func _cahaya_lilin(di: Vector2) -> PointLight2D:
	var warna := Gradient.new()
	warna.colors = PackedColorArray([Color(1.0, 0.72, 0.38), Color(0.0, 0.0, 0.0)])
	var gambar := GradientTexture2D.new()
	gambar.gradient = warna
	gambar.fill = GradientTexture2D.FILL_RADIAL
	gambar.fill_from = Vector2(0.5, 0.5)
	gambar.fill_to = Vector2(1.0, 0.5)
	gambar.width = 200
	gambar.height = 200
	var l := PointLight2D.new()
	l.texture = gambar
	l.energy = 1.3
	l.position = di
	return l


func menjelang_ulangan() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(19, 40)
	await _kamar("malam", Vector2(116, 146), "Belajar malam, setelah Isya")
	u.pemain.hadap(Vector2(170, 146))
	u.pemain.duduk()
	u.tambah("asep", Vector2(174, 146), Vector2.LEFT).duduk()
	var p := await ui.pilih("asep", "sedih", "Asep", "Besok ulangan geografi, dan aku belum paham satu pun. Bagaimana, nih?", ["Ajari Asep membaca peta.", "Belajar sendiri dulu.", "Besok saja dipikirkan."])
	Keadaan.tanda["asep_siap"] = p == 0
	Keadaan.ubah("ilmu", [3, 4, 0][p])
	Keadaan.ubah("hati", [4, 0, 2][p])
	Keadaan.ubah("kepercayaan", [4, -1, 0][p])
	Keadaan.catat(["Kamu mengajari Asep membaca peta sampai paham.", "Kamu belajar sendiri, dan Asep membuka-buka buku tanpa bertanya lagi.", "Kamu dan Asep sama-sama tidak belajar."][p])
	await ui.bicara("asep", ["senyum", "sedih", "senyum"][p], "Asep", ["Oh, jadi garis cokelat itu ketinggian! Kok kalau kamu yang jelaskan gampang?", "Ya sudah. Aku lihat-lihat gambarnya saja dulu.", "Setuju! Eh, tapi kalau besok kosong semua bagaimana?"][p])


func ulangan() -> void:
	var rutin := Rutin.new(u)
	rutin._sarapan_singkat()
	await _halaman("pagi", Vector2(522, 112), "Sarapan di dapur, lalu berangkat")
	await u.datangi("gerbang", "Berangkat ke sekolah")
	await rutin._masuk_kelas("Ulangan geografi")
	await ui.bicara("ustadz", "tegas", "Ustadz", "Tutup semua buku. Kerjakan sendiri-sendiri.")
	if Keadaan.tanda.get("asep_siap", false):
		Keadaan.catat("Asep mengerjakan ulangannya sendiri, berkat belajar denganmu.", true)
		Keadaan.ubah("hati", 3)
		await ui.bicara("asep", "senyum", "Asep", "Tenang, hari ini aku tidak akan melirik. Aku sudah siap!")
	else:
		var p := await ui.pilih("asep", "kaget", "Asep", "Sst! Nomor dua apa? Geser sedikit kertasmu...", ["Menggeleng, lalu janji mengajarinya nanti.", "Geser kertasnya."])
		if p == 0:
			Keadaan.ubah("kepercayaan", 2)
			Keadaan.catat("Asep minta jawaban ulangan, tetapi kamu menggeleng.", true)
			await ui.bicara("asep", "sedih", "Asep", "Ya sudah... tapi janji, ya, nanti ajari aku.")
		else:
			Keadaan.ubah("kepercayaan", -8)
			Keadaan.catat("Kamu memberi contekan, dan kalian berdua ketahuan.", true)
			await ui.bicara("ustadz", "tegas", "Ustadz", "Kalian berdua. Selesaikan ulangannya di depan, di samping meja saya.")
	await rutin.pelajaran_pertama(Rutin.PELAJARAN[Keadaan.hari])


func balasan_surat() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(13, 10)
	await _kamar("pagi", Vector2(110, 170), "Ada surat dari rumah")
	u.tambah("ketua-santai", Vector2(140, 170), Vector2.LEFT)
	u.pemain.hadap(Vector2(140, 170))
	await ui.bicara("ketua-santai", "senyum", "Ketua ruangan", "Ini, titipan dari kantor pos. Tulisannya rapi sekali.")
	var p := int(Keadaan.tanda.get("surat", 0))
	await ui.bicara("ibu", "senyum", "Surat Ibu", ["Alhamdulillah kalau betah. Tapi kalau sedang sedih, cerita juga, ya. Ibu tidak apa-apa.", "Ibu juga kangen. Kalau kamu pulang, Ibu masakkan sayur asem dan ikan asin.", "Ini ada sedikit tambahan dari Bapak. Dihemat, ya, sampai akhir bulan."][p])
	Keadaan.ubah("hati", 8)
	if p == 2:
		Keadaan.bayar(-3000)
	Keadaan.catat("Balasan surat dari Ibu sampai. Kamu membacanya dua kali." if p != 2 else "Balasan surat dari Ibu sampai, bersama uang Rp3000 dari Bapak.", true)


func ujang_meriang() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(20, 0)
	await _kamar("malam", Vector2(144, 180), "Belajar malam, setelah Isya")
	_ujang_di_ranjang()
	u.tambah("ketua", Vector2(214, 110))
	u.tambah_tempat("ujang", Vector2(60, 156), "Dekati")
	await u.datangi("ujang", "Ujang menggigil di ranjangnya")
	u.pemain.hadap(Vector2(30, 156))
	var p := await ui.pilih("ujang", "sedih", "Ujang", "Tidak apa-apa, cuma kedinginan. Jangan bilang siapa-siapa.", ["Pinjamkan jaket, lalu beri tahu ketua ruangan.", "Suruh dia tidur lebih awal.", "Biarkan, mungkin cuma capek."])
	Keadaan.tanda["jaket"] = p == 0
	Keadaan.ubah("hati", [4, 1, 0][p])
	Keadaan.ubah("kepercayaan", [5, 1, -2][p])
	Keadaan.catat(["Kamu meminjamkan jaket untuk Ujang yang meriang.", "Kamu menyuruh Ujang tidur lebih awal.", "Ujang menggigil, dan kamu mengira ia cuma capek."][p], p == 0)
	if p == 0:
		await ui.bicara("ketua", "senyum", "Ketua ruangan", "Bagus kamu bilang. Biar aku yang minta obat ke ustadz piket.")
	else:
		await ui.bicara("ujang", "sedih", "Ujang", ["", "Iya, aku coba tidur.", "Iya... paling besok juga sembuh."][p])


func kamis_sore() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(16, 10)
	await _kamar("sore", Vector2(96, 178), "Kamis sore, setelah Asar")
	_ujang_di_ranjang()
	u.tambah("ketua-santai", Vector2(130, 178), Vector2.LEFT)
	u.tambah("andi", Vector2(214, 150), Vector2.LEFT)
	u.pemain.hadap(Vector2(130, 178))
	var p := await ui.pilih("ketua-santai", "senyum", "Ketua ruangan", "Yang mau pulang boleh berangkat sekarang. Besok sore, sebelum jam lima, sudah harus di sini lagi. Kamu bagaimana?", ["Tetap di pondok.", "Pulang ke rumah."])
	Keadaan.tanda["pulang"] = p == 1
	if p == 0:
		Keadaan.ubah("kepercayaan", 2)
		Keadaan.catat("Kamu memilih tetap di pondok pada akhir minggu pertama.")
		await ui.bicara("andi", "senyum", "Andi", "Asyik, ada temannya! Rumahku terlalu jauh kalau cuma semalam.")
		return
	Keadaan.catat("Kamu pulang ke rumah untuk pertama kalinya.", true)
	await ui.bicara("andi", "sedih", "Andi", "Enak, ya, rumahnya dekat. Salam buat ibumu.")
	await u.datangi("pintu", "Berangkat pulang")
	await _halaman("sore", Vector2(104, 112))
	await u.datangi("gerbang", "Pergi ke gerbang")


func di_rumah() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(18, 45)
	await u.pindah("rumah", "malam", Vector2(144, 190), "Dua kali naik angkot, lalu sampai")
	var ibu := u.tambah("ibu", Vector2(170, 88))
	u.tambah_tempat("ibu", Vector2(144, 164), "Salam")
	await u.datangi("ibu", "Temui Ibu")
	await ibu.jalan_ke(Vector2(170, 164))
	ibu.hadap(u.pemain.position)
	u.pemain.hadap(ibu.position)
	await ui.bicara("ibu", "senyum", "Ibu", "Ya Allah, kurusan! Sini, duduk. Sayur asemnya masih hangat.")
	var p := await ui.pilih("ibu", "senyum", "Ibu", "Bagaimana di pondok? Cerita sama Ibu.", ["Ceritakan yang seru-seru.", "Mengaku sering kangen rumah.", "Bilang tidak mau kembali."])
	match p:
		0:
			Keadaan.ubah("hati", 10)
			Keadaan.catat("Kamu bercerita sampai nasi di piringmu dingin.", true)
			await ui.bicara("ibu", "senyum", "Ibu", "Antre mandi saja bisa jadi cerita, ya. Ibu jadi ikut tertawa.")
		1:
			Keadaan.ubah("hati", 14)
			Keadaan.catat("Kamu mengaku sering kangen, dan ternyata Ibu juga.", true)
			await ui.bicara("ibu", "sedih", "Ibu", "Ibu juga. Kamarmu Ibu sapu tiap pagi, padahal tidak ada yang memakai.")
		2:
			Keadaan.ubah("hati", 6)
			Keadaan.catat("Kamu bilang tidak mau kembali. Ibu mendengarkan sampai selesai.", true)
			await ui.bicara("ibu", "sedih", "Ibu", "Minggu pertama memang paling berat. Kita coba satu minggu lagi, ya? Kalau tetap berat, kita bicarakan lagi.")
	Keadaan.ubah("tenaga", 40)
	Keadaan.tanda["begadang"] = false


func kembali_ke_pondok() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(14, 0)
	await u.pindah("rumah", "pagi", Vector2(130, 164), "Jumat siang di rumah")
	u.tambah("ibu", Vector2(164, 164), Vector2.LEFT)
	u.pemain.hadap(Vector2(164, 164))
	Keadaan.bayar(-3000)
	Keadaan.persediaan += 2
	await ui.bicara("ibu", "senyum", "Ibu", "Ini uang saku, sampo, dan kering tempe. Bagi sama teman sekamar, ya.")
	u.tambah_tempat("pintu", Vector2(144, 194), "Keluar")
	await u.datangi("pintu", "Berangkat ke pondok")
	Keadaan.atur_jam(16, 40)
	await _halaman("sore", Vector2(240, 300), "Gerbang pondok, sebelum pukul lima")
	await u.datangi("asrama", "Kembali ke kamar")
	await _kamar("sore", Vector2(144, 180))
	_ujang_di_ranjang()
	u.tambah("rizal", Vector2(174, 160), Vector2.LEFT)
	u.tambah("asep", Vector2(174, 184), Vector2.LEFT)
	u.pemain.hadap(Vector2(174, 160))
	var p := await ui.pilih("asep", "senyum", "Asep", "Kamu bawa apa? Baunya sampai ke pintu!", ["Ajak semua ke dapur, makan bersama.", "\"Tidak bawa apa-apa.\""])
	if p == 0:
		Keadaan.ubah("hati", 6)
		Keadaan.ubah("kepercayaan", 6)
		Keadaan.catat("Kering tempe buatan Ibu habis dalam lima menit di dapur.", true)
		await ui.bicara("rizal", "senyum", "Rizal", "Ibumu harus ikut mondok di sini. Bagian dapur!")
	else:
		Keadaan.tanda["pelit"] = true
		Keadaan.ubah("kepercayaan", -5)
		Keadaan.catat("Kamu menyembunyikan kering tempe di lemari.", true)
		await ui.bicara("rizal", "kaget", "Rizal", "Oh, begitu. Kirain bau tempe itu dari tasmu.")
