class_name Sehari
extends RefCounted
## Cerita satu hari Jumat, dari bangun sebelum Subuh sampai tidur.

const SUBUH := 4 * 60 + 40
const KATA := [
	["كِتَابٌ", ["Buku", "Pintu", "Air"], 0],
	["بَابٌ", ["Rumah", "Pintu", "Pena"], 1],
	["قَلَمٌ", ["Kursi", "Buku", "Pena"], 2],
]

var u: Utama
var ui: Antarmuka


func _init(utama: Utama) -> void:
	u = utama
	ui = utama.ui


func mulai() -> void:
	await bangun()
	await antre()
	await subuh()
	await sarapan()
	await bersih_bersih()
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


func bangun() -> void:
	await _kamar("subuh", Vector2(66, 150), "Pondok di tengah sawah, Garut 1997\nJumat, sebelum Subuh")
	var ketua := u.tambah("ketua", Vector2(92, 150), Vector2.LEFT)
	u.pemain.hadap(ketua.position)
	await ui.bicara("ketua", "tegas", "Ketua ruangan", "Bangun, bangun! Sebentar lagi Subuh. Antrean kamar mandi sudah panjang!")
	var p := await ui.pilih("pemain-santai", "sedih", "Kamu", "Mata masih berat sekali.", ["Langsung bangun.", "Lima menit lagi..."])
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
	await _kamar("pagi", Vector2(116, 134), "Sarapan")
	u.tambah("rizal", Vector2(174, 134), Vector2.LEFT)
	u.tambah("asep", Vector2(146, 112))
	u.pemain.hadap(Vector2(160, 134))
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


func bersih_bersih() -> void:
	Keadaan.atur_jam(7, 0)
	await _kamar("pagi", Vector2(144, 170), "Jumat bersih-bersih")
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


## Mengembalikan benar kalau pemain sendiri yang terlambat pulang dari kota.
func siang() -> bool:
	Keadaan.atur_jam(13, 0)
	await _kamar("pagi", Vector2(110, 170), "Bebas sampai pukul 17.00")
	u.tambah("asep", Vector2(140, 170), Vector2.LEFT)
	u.pemain.hadap(Vector2(140, 170))
	var p := await ui.pilih("asep", "senyum", "Asep", "Aku mau ke kota, beli sampo sama mie instan. Ikut?", ["Ikut ke kota.", "Di pondok saja, mau nonton TV."])
	if p == 1:
		Keadaan.ubah("hati", 5)
		Keadaan.atur_jam(17, 25)
		await ui.tutup_tirai("Satu ruangan berebut memilih acara TV")
		await ui.buka_tirai(1.4)
		await ui.bicara("rizal", "kaget", "Rizal", "Sudah lewat jam lima, Asep belum pulang! Ustadz sudah mulai keliling.")
		await ui.bicara("pemain-santai", "tegas", "Kamu", "Aku jemput ke gerbang. Jangan bilang siapa-siapa dulu.")
		Keadaan.catat("Kamu menonton TV bersama teman, lalu menjemput Asep di gerbang.")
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
	u.tambah_tempat("andi", Vector2(214, 164), "Dekati")
	u.tambah("andi", Vector2(224, 160), Vector2.RIGHT)
	await u.datangi("andi", "Ada yang menangis pelan di pojok")
	u.pemain.hadap(Vector2(224, 160))
	var p := await ui.pilih("andi", "sedih", "Andi", "Aku... kangen rumah. Kamu jangan cerita ke yang lain, ya.", ["Duduk menemani sampai dia tenang.", "Ajak makan mie instan bertiga.", "Tidur saja, besok juga lupa."])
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
