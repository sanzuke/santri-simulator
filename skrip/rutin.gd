class_name Rutin
extends Cerita
## Kegiatan yang berulang setiap hari: bangun, antre, Subuh, sekolah, istirahat, siang, dan tidur.

const SUBUH := 4 * 60 + 40
## Tenaga di bawah angka ini membuat pemain mengantuk di kelas.
const LELAH := 50
## Kosakata per hari: [kata, arti yang benar, arti lain, arti lain]. Hari Jumat mengulang kata minggu itu.
const KATA := {
	"Sabtu": [["كِتَابٌ", "Buku", "Pintu", "Air"], ["بَابٌ", "Pintu", "Rumah", "Pena"], ["قَلَمٌ", "Pena", "Kursi", "Buku"]],
	"Ahad": [["بَيْتٌ", "Rumah", "Pintu", "Masjid"], ["مَسْجِدٌ", "Masjid", "Rumah", "Buku"], ["مَاءٌ", "Air", "Pena", "Kursi"]],
	"Senin": [["شَمْسٌ", "Matahari", "Bulan", "Air"], ["قَمَرٌ", "Bulan", "Bintang", "Matahari"], ["نَجْمٌ", "Bintang", "Rumah", "Bulan"]],
	"Selasa": [["كُرْسِيٌّ", "Kursi", "Meja", "Buku"], ["مَكْتَبٌ", "Meja", "Kunci", "Pintu"], ["مِفْتَاحٌ", "Kunci", "Kursi", "Pena"]],
	"Rabu": [["يَدٌ", "Tangan", "Mata", "Kepala"], ["رَأْسٌ", "Kepala", "Tangan", "Bintang"], ["عَيْنٌ", "Mata", "Kepala", "Air"]],
	"Kamis": [["صَدِيقٌ", "Teman", "Ayah", "Meja"], ["أَبٌ", "Ayah", "Ibu", "Teman"], ["أُمٌّ", "Ibu", "Teman", "Ayah"]],
}
## Pelajaran per hari: [nama, [[pertanyaan, jawaban benar, jawaban lain, jawaban lain], ...]].
const PELAJARAN := {
	"Sabtu": ["Matematika", [["Berapa 12 dikali 8?", "96", "86", "106"], ["Berapa akar dari 144?", "12", "14", "72"], ["Tiga perempat sama dengan berapa persen?", "75 persen", "34 persen", "60 persen"]]],
	"Ahad": ["IPA", [["Planet mana yang paling dekat dengan Matahari?", "Merkurius", "Venus", "Mars"], ["Tumbuhan hijau membuat makanannya lewat apa?", "Fotosintesis", "Penguapan", "Pembuahan"], ["Bagian tumbuhan mana yang menyerap air dari tanah?", "Akar", "Daun", "Bunga"]]],
	"Senin": ["Sejarah", [["Kapan Indonesia memproklamasikan kemerdekaan?", "17 Agustus 1945", "1 Juni 1945", "28 Oktober 1928"], ["Di kota mana Konferensi Asia Afrika 1955 diadakan?", "Bandung", "Jakarta", "Yogyakarta"], ["Tahun berapa Sumpah Pemuda diikrarkan?", "1928", "1908", "1945"]]],
	"Selasa": ["Bahasa Indonesia", [["Apa lawan kata dari rajin?", "Malas", "Tekun", "Pandai"], ["Mana kata kerja dalam kalimat \"Rizal menyapu kamar\"?", "Menyapu", "Rizal", "Kamar"], ["Mana penulisan yang baku?", "Apotek", "Apotik", "Apothek"]]],
	"Rabu": ["Geografi", [["Apa ibu kota Jawa Barat?", "Bandung", "Bogor", "Garut"], ["Selat apa yang memisahkan Jawa dan Sumatra?", "Selat Sunda", "Selat Bali", "Selat Malaka"], ["Gunung apa yang tertinggi di Pulau Jawa?", "Semeru", "Merapi", "Slamet"]]],
	"Kamis": ["Bahasa Inggris", [["Apa arti kata \"book\"?", "Buku", "Meja", "Tas"], ["Apa arti kata \"yesterday\"?", "Kemarin", "Besok", "Hari ini"], ["Lengkapi: \"I ... a student.\"", "am", "is", "are"]]],
}
const ANTRE_PAGI := {"Sabtu": ["minta", "salip"], "Ahad": [], "Senin": ["", "salip"], "Selasa": ["minta"], "Rabu": [], "Kamis": ["salip", "minta"], "Jumat": ["minta", "salip"]}
const BANGKU := Vector2(108, 126)


## Menampilkan pilihan dengan urutan acak. Mengembalikan benar kalau jawaban pertama yang dipilih.
func _tanya(arab: String, sebutan: String, isi: String, jawaban: Array) -> bool:
	var acak := jawaban.duplicate()
	if ui.pemilih.is_null():
		acak.shuffle()
	var p: int
	if arab != "":
		p = await ui.tanya_kata(arab, acak)
	else:
		p = await ui.pilih("ustadz", "senyum", sebutan, isi, acak)
	return acak[p] == jawaban[0]


func bangun() -> void:
	u.pakaian = "pemain-santai"
	var begadang: bool = Keadaan.tanda.get("begadang", false)
	var pertama := Keadaan.hari == "Sabtu"
	Keadaan.atur_jam(4, 14 if begadang else 10)
	await _kamar("subuh", Vector2(66, 150), ("Pondok di tengah sawah, Garut 1997\n" if pertama else "") + "%s, sebelum Subuh" % Keadaan.hari)
	if pertama:
		await ui.bicara("", "", "", "Geser jari atau pakai tombol panah untuk berjalan. Tekan tombol kuning untuk beraksi.")
	var ketua := u.tambah("ketua", Vector2(92, 150), Vector2.LEFT)
	u.pemain.hadap(ketua.position)
	await ui.bicara("ketua", "tegas", "Ketua ruangan", {
		"Sabtu": "Bangun, bangun! Sebentar lagi Subuh. Habis ini Baiat di lapangan, jangan sampai telat.",
		"Ahad": "Bangun! Antrean kamar mandi masih pendek, lho.",
		"Senin": "Ayo bangun. Airnya dingin, tapi segar!",
		"Selasa": "Subuh, Subuh! Yang paling akhir melipat semua selimut!",
		"Rabu": "Bangun. Hari ini ada ulangan, kan?",
		"Kamis": "Bangun! Hari terakhir sekolah minggu ini.",
		"Jumat": "Bangun, bangun! Sebentar lagi Subuh. Antrean kamar mandi sudah panjang!"}[Keadaan.hari])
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


func antre_pagi() -> void:
	u.pakaian = "pemain-santai"
	await u.pindah("kamar-mandi", "subuh", Vector2(144, 196))
	await Antre.new(u).mainkan(ANTRE_PAGI[Keadaan.hari], 3, "pasta gigi" if Keadaan.hari == "Kamis" else "sampo")


func antre_sore() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(16, 15)
	await u.pindah("kamar-mandi", "sore", Vector2(144, 196), "Asar berjamaah, lalu antre mandi lagi")
	await Antre.new(u).mainkan(["minta"] if Keadaan.hari == "Senin" else ["salip"], 2, "pasta gigi")
	Keadaan.persediaan = maxi(0, Keadaan.persediaan - 1)


func subuh() -> void:
	u.pakaian = "pemain"
	var telat := Keadaan.menit > SUBUH
	await _halaman("subuh", Vector2(71, 246))
	await u.datangi("masjid", "Subuh mulai, cepat!" if telat else "Berangkat ke masjid")
	await u.pindah("masjid", "subuh", Vector2(144, 190), "Shalat Subuh berjamaah")
	Keadaan.atur_jam(5, 5)
	var ustadz := u.tambah("ustadz", Vector2(144, 84))
	u.tambah("rizal", Vector2(110, 120), Vector2.UP)
	u.tambah("andi", Vector2(180, 120), Vector2.UP)
	if telat:
		Keadaan.catat("Kamu terlambat shalat Subuh berjamaah dan disuruh push-up.")
		Keadaan.tanda["telat_subuh"] = Keadaan.tanda.get("telat_subuh", 0) + 1
		var asep := u.tambah("asep", Vector2(176, 176), Vector2.UP)
		await ustadz.jalan_ke(Vector2(144, 150))
		await ui.bicara("ustadz", "tegas", "Ustadz", "Kalian masbuk. Tahu sendiri, kan? Push-up dua puluh kali.")
		u.pemain.position = Vector2(130, 180)
		await PushUp.jalankan(u, asep)
		await ui.bicara("ustadz", "senyum", "Ustadz", "Bagus. Besok bangunnya lebih awal, ya. Sekarang duduk, kita belajar.")
		Keadaan.ubah("kepercayaan", -4)
	else:
		Keadaan.catat("Kamu tiba di masjid sebelum Subuh berjamaah dimulai.")
		Keadaan.ubah("kepercayaan", 2)
		await u.pemain.jalan_ke(Vector2(144, 124))
		await ui.bicara("ustadz", "senyum", "Ustadz", "Hari ini kita ulang kosakata minggu ini." if Keadaan.hari == "Jumat" else "Semua sudah rapi. Kita belajar kosakata dulu sebelum sarapan.")
	var kata: Array = KATA.get(Keadaan.hari, [])
	if kata.is_empty():
		for h in KATA:
			kata = kata + [KATA[h].pick_random()]
		kata.shuffle()
		kata = kata.slice(0, 3)
	var benar := 0
	for k in kata:
		if await _tanya(k[0], "", "", k.slice(1)):
			benar += 1
			Keadaan.ubah("ilmu", 1)
			await ui.bicara("ustadz", "senyum", "Ustadz", "Betul!")
		else:
			await ui.bicara("ustadz", "kaget", "Ustadz", "Belum tepat. Artinya %s." % k[1].to_lower())
	Keadaan.catat("Kamu menjawab %d dari %d kosakata Arab dengan benar." % [benar, kata.size()])


func _sarapan_singkat() -> void:
	u.pakaian = "pemain"
	Keadaan.atur_jam(6, 0)
	Keadaan.ubah("tenaga", 12)


## Memasang ruang kelas dengan teman-teman di bangkunya, lalu menunggu pemain duduk.
func _masuk_kelas(tulisan: String) -> void:
	Keadaan.atur_jam(7, 0)
	await u.pindah("kelas", "pagi", Vector2(144, 192), tulisan)
	u.tambah("ustadz", Vector2(144, 78))
	for t in [["andi", Vector2(42, 126)], ["ketua", Vector2(180, 126)], ["pemain", Vector2(246, 126)], ["rizal", Vector2(42, 174)], ["asep", Vector2(108, 174)], ["ujang", Vector2(180, 174)]]:
		if t[0] == "ujang" and Keadaan.hari == "Kamis":
			continue  # sakit sejak Rabu malam
		u.tambah(t[0], t[1], Vector2.UP).duduk()
	u.tambah_tempat("bangku", BANGKU, "Duduk")
	await u.datangi("bangku", "Duduk di bangkumu")
	u.pemain.position = BANGKU
	u.pemain.hadap(BANGKU + Vector2.UP)
	u.pemain.duduk()


func sekolah() -> void:
	if Keadaan.hari != "Sabtu":
		_sarapan_singkat()
		await _halaman("pagi", Vector2(522, 112), "Sarapan di dapur, lalu berangkat")
	else:
		u.pakaian = "pemain"
		await _halaman("pagi", Vector2(300, 200))
	await u.datangi("gerbang", "Berangkat ke sekolah")
	var pelajaran: Array = PELAJARAN[Keadaan.hari]
	await _masuk_kelas("Pelajaran pertama: %s" % pelajaran[0])
	await pelajaran_pertama(pelajaran)


func pelajaran_pertama(pelajaran: Array) -> void:
	var soal: Array = pelajaran[1]
	if Keadaan.ukuran.tenaga < LELAH:
		await ui.bicara("pemain", "sedih", "Kamu", "Papan tulisnya jadi dua. Mengantuk sekali...")
		if not await Kantuk.jalankan(u):
			Keadaan.ubah("kepercayaan", -3)
			Keadaan.catat("Kamu tertidur di kelas.", true)
			await ui.bicara("ustadz", "tegas", "Ustadz", "Yang di depan sini, cuci muka dulu! Semalam tidur jam berapa?")
			soal = soal.slice(1)
	var benar := 0
	for s in soal:
		if await _tanya("", pelajaran[0], s[0], s.slice(1)):
			benar += 1
			Keadaan.ubah("ilmu", 2)
			await ui.bicara("ustadz", "senyum", "Ustadz", "Tepat.")
		else:
			await ui.bicara("ustadz", "tegas", "Ustadz", "Belum tepat. Jawabannya %s." % s[1])
	Keadaan.ubah("tenaga", -14)
	Keadaan.catat("%s: %d dari %d jawabanmu benar." % [pelajaran[0], benar, PELAJARAN[Keadaan.hari][1].size()])


func istirahat() -> void:
	u.pakaian = "pemain"
	Keadaan.atur_jam(9, 0)
	await _halaman("pagi", Vector2(240, 250), "Istirahat satu jam")
	u.tambah("andi", Vector2(360, 250), Vector2.LEFT)
	u.tambah("rizal", Vector2(262, 114), Vector2.LEFT)
	match await u.datangi_salah_satu(["koperasi", "teras", "masjid"], "Istirahat: pilih tempat"):
		"koperasi":
			await _koperasi()
		"teras":
			await _mengobrol()
		"masjid":
			Keadaan.ubah("ilmu", 2)
			Keadaan.ubah("tenaga", 5)
			Keadaan.catat("Waktu istirahat kamu membaca buku di serambi masjid yang sejuk.")
			await ui.bicara("pemain", "senyum", "Kamu", "Di serambi masjid sejuk. Sambil istirahat, aku baca satu bab.")
	await ui.tutup_tirai("Pelajaran kedua, Zuhur berjamaah,\nlalu makan siang di dapur")
	Keadaan.ubah("tenaga", -4)
	Keadaan.atur_jam(13, 0)
	await u.jeda(1.2)


func _koperasi() -> void:
	u.pemain.hadap(Vector2(334, 266))
	var p := await ui.pilih("", "", "Koperasi santri", "Persediaan sampo dan pasta gigimu tinggal %d." % Keadaan.persediaan, ["Beli sampo dan pasta gigi, Rp1000.", "Beli gorengan untuk berdua, Rp500.", "Lihat-lihat saja."])
	if p < 2 and Keadaan.uang < [1000, 500][p]:
		await ui.bicara("", "", "Koperasi santri", "Uangnya kurang. Menabung dulu, ya.")
		return
	match p:
		0:
			Keadaan.bayar(1000)
			Keadaan.persediaan += 2
			Keadaan.catat("Kamu membeli sampo dan pasta gigi di koperasi.")
		1:
			Keadaan.bayar(500)
			Keadaan.ubah("hati", 4)
			Keadaan.ubah("tenaga", 5)
			Keadaan.ubah("kepercayaan", 2)
			Keadaan.catat("Kamu makan gorengan berdua dengan Andi di depan koperasi.")
			await ui.bicara("andi", "senyum", "Andi", "Wah, bakwannya masih panas! Besok gantian aku yang beli.")


func _mengobrol() -> void:
	Keadaan.ubah("hati", 5)
	Keadaan.ubah("tenaga", 3)
	Keadaan.catat("Waktu istirahat kamu mengobrol dengan Rizal di teras.")
	await ui.bicara("rizal", "senyum", "Rizal", {
		"Sabtu": "Kamu sudah hafal nama teman sekamar? Aku saja masih suka tertukar.",
		"Ahad": "Kakakku dulu juga mondok di sini. Katanya yang paling dirindukan justru antre mandinya.",
		"Senin": "Kalau lampu mati, jangan kaget. Di sini sering, apalagi kalau hujan.",
		"Selasa": "Besok ulangan geografi. Asep belum buka buku sama sekali, tuh.",
		"Rabu": "Ujang dari tadi diam saja. Biasanya dia yang paling ribut.",
		"Kamis": "Nanti sore ada yang pulang ke rumah. Kalau kamu bagaimana?"}[Keadaan.hari])


func siang() -> void:
	u.pakaian = "pemain-santai"
	Keadaan.atur_jam(13, 30)
	await _halaman("pagi", Vector2(522, 112), "Bebas sampai Asar")
	u.tambah_tempat("lapangan", Vector2(300, 200), "Main")
	var asep := u.tambah("asep", Vector2(326, 200), Vector2.LEFT)
	match await u.datangi_salah_satu(["asrama", "masjid", "lapangan"], "Siang ini mau ke mana?"):
		"asrama":
			Keadaan.ubah("tenaga", 18)
			Keadaan.catat("Siangnya kamu tidur sebentar di kamar.")
			await ui.tutup_tirai("Tidur siang")
			await u.jeda(1.0)
		"masjid":
			Keadaan.ubah("ilmu", 4)
			Keadaan.ubah("hati", 2)
			Keadaan.ubah("tenaga", -3)
			Keadaan.catat("Siangnya kamu mengerjakan tugas bersama Rizal.")
			await ui.bicara("rizal", "senyum", "Rizal", "Yang ini caranya begini. Nah, kan, kalau berdua cepat selesai.")
		"lapangan":
			await ui.bicara("asep", "senyum", "Asep", "Akhirnya ada lawan! Ayo, sebelum Asar.")
			if Keadaan.hari in ["Ahad", "Selasa"]:
				await _main_bola(asep)
			else:
				await _main_basket(asep)
	Keadaan.atur_jam(16, 0)


func tidur() -> void:
	var larut: bool = Keadaan.tanda.get("begadang", false)
	if Keadaan.hari != "Kamis":  # malam Jumat sudah menentukan sendiri
		u.pakaian = "pemain-santai"
		Keadaan.atur_jam(21, 0)
		await _kamar("malam", Vector2(66, 170))
		u.tambah("rizal", Vector2(92, 170), Vector2.LEFT)
		u.pemain.hadap(Vector2(92, 170))
		larut = await ui.pilih("rizal", "senyum", "Rizal", "Sudah jam sembilan. Kamu mau tidur, atau mengobrol dulu?", ["Tidur sekarang.", "Mengobrol sampai larut."]) == 1
		if larut:
			Keadaan.ubah("hati", 5)
			Keadaan.catat("Kamu mengobrol dengan Rizal sampai larut.")
	Keadaan.tanda["begadang"] = larut
	Keadaan.ubah("tenaga", 4 if larut else 18)
	Keadaan.ubah("hati", -3)
