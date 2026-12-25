class_name Minggu
extends RefCounted
## Satu minggu sebagai daftar kegiatan. Game disimpan di awal setiap kegiatan. Baca ADR-0005.

const HARI := ["Sabtu", "Ahad", "Senin", "Selasa", "Rabu", "Kamis", "Jumat"]
## [hari, bagian cerita, nama fungsi, syarat]. Syarat "pondok" atau "rumah" bergantung pilihan Kamis sore.
const KEGIATAN := [
	["Sabtu", "rutin", "bangun"], ["Sabtu", "rutin", "antre_pagi"], ["Sabtu", "rutin", "subuh"], ["Sabtu", "kejadian", "baiat"],
	["Sabtu", "rutin", "sekolah"], ["Sabtu", "rutin", "istirahat"], ["Sabtu", "rutin", "siang"], ["Sabtu", "kejadian", "surat"], ["Sabtu", "rutin", "tidur"],
	["Ahad", "rutin", "bangun"], ["Ahad", "rutin", "antre_pagi"], ["Ahad", "rutin", "subuh"],
	["Ahad", "rutin", "sekolah"], ["Ahad", "rutin", "istirahat"], ["Ahad", "rutin", "siang"], ["Ahad", "kejadian", "suara_sawah"], ["Ahad", "rutin", "tidur"],
	["Senin", "rutin", "bangun"], ["Senin", "rutin", "antre_pagi"], ["Senin", "rutin", "subuh"],
	["Senin", "rutin", "sekolah"], ["Senin", "rutin", "istirahat"], ["Senin", "rutin", "siang"], ["Senin", "rutin", "antre_sore"], ["Senin", "kejadian", "mati_lampu"], ["Senin", "rutin", "tidur"],
	["Selasa", "rutin", "bangun"], ["Selasa", "rutin", "antre_pagi"], ["Selasa", "rutin", "subuh"],
	["Selasa", "rutin", "sekolah"], ["Selasa", "rutin", "istirahat"], ["Selasa", "rutin", "siang"], ["Selasa", "kejadian", "menjelang_ulangan"], ["Selasa", "rutin", "tidur"],
	["Rabu", "rutin", "bangun"], ["Rabu", "rutin", "antre_pagi"], ["Rabu", "rutin", "subuh"],
	["Rabu", "kejadian", "ulangan"], ["Rabu", "rutin", "istirahat"], ["Rabu", "kejadian", "balasan_surat"], ["Rabu", "rutin", "siang"], ["Rabu", "rutin", "antre_sore"], ["Rabu", "kejadian", "ujang_meriang"], ["Rabu", "rutin", "tidur"],
	["Kamis", "rutin", "bangun"], ["Kamis", "rutin", "antre_pagi"], ["Kamis", "rutin", "subuh"],
	["Kamis", "rutin", "sekolah"], ["Kamis", "rutin", "istirahat"], ["Kamis", "kejadian", "kamis_sore"],
	["Kamis", "jumat", "malam_jumat", "pondok"], ["Kamis", "rutin", "tidur", "pondok"], ["Kamis", "kejadian", "di_rumah", "rumah"],
	["Jumat", "rutin", "bangun", "pondok"], ["Jumat", "rutin", "antre_pagi", "pondok"], ["Jumat", "rutin", "subuh", "pondok"], ["Jumat", "jumat", "sarapan", "pondok"],
	["Jumat", "jumat", "bersih_bersih", "pondok"], ["Jumat", "jumat", "olahraga", "pondok"], ["Jumat", "jumat", "siang", "pondok"], ["Jumat", "jumat", "sidak", "pondok"],
	["Jumat", "kejadian", "kembali_ke_pondok", "rumah"], ["Jumat", "jumat", "malam"],
]

## Dipancarkan setelah satu hari selesai, dipakai pengujian.
signal hari_selesai(hari: String)

var u: Utama
var _bagian: Dictionary


func _init(utama: Utama) -> void:
	u = utama
	_bagian = {"rutin": Rutin.new(u), "kejadian": Kejadian.new(u), "jumat": Jumat.new(u)}


func mulai() -> void:
	if u.ui.pemilih.is_null():
		await _layar_judul()
	else:
		Keadaan.mulai_ulang()
		if u.mulai_dari != "":
			Keadaan.langkah = KEGIATAN.find_custom(func(k): return k[0] == u.mulai_dari)
	while Keadaan.langkah < KEGIATAN.size():
		var k: Array = KEGIATAN[Keadaan.langkah]
		if k.size() < 4 or (k[3] == "rumah") == Keadaan.tanda.get("pulang", false):
			Keadaan.hari = k[0]
			Keadaan.simpan()
			await _bagian[k[1]].call(k[2])
		Keadaan.langkah += 1
		if Keadaan.langkah < KEGIATAN.size() and KEGIATAN[Keadaan.langkah][0] != k[0]:
			await _akhir_hari(k[0])
	Keadaan.simpan()
	await _akhir_minggu()
	Keadaan.hapus_simpanan()


func _layar_judul() -> void:
	u.ui.tampilkan_status(false)
	u.pasang_lokasi("halaman", "senja", Vector2(240, 150))
	u.pemain.hide()
	await u.ui.buka_tirai()
	var isi := Keadaan.baca_simpanan()
	var keterangan := ""
	if not isi.is_empty():
		keterangan = "%s, %02d.%02d" % [isi.hari, int(isi.menit) / 60, int(isi.menit) % 60]
	var lanjut := await u.ui.layar_judul(keterangan)
	await u.ui.tutup_tirai()
	if lanjut:
		Keadaan.pasang(isi)
	else:
		Keadaan.mulai_ulang()
	u.ui.tampilkan_status(true)


func _akhir_hari(hari: String) -> void:
	await u.ui.tutup_tirai()
	await u.ui.ringkasan("Catatan hari %s" % hari, Keadaan.catatan, "Lanjut ke hari berikutnya")
	Keadaan.catatan.clear()
	hari_selesai.emit(hari)


func _akhir_minggu() -> void:
	await u.ui.tutup_tirai()
	var baris := Keadaan.kenangan.duplicate()
	var telat: int = Keadaan.tanda.get("telat_subuh", 0)
	baris.append("Kamu tidak pernah terlambat Subuh berjamaah." if telat == 0 else "Kamu %d kali terlambat Subuh berjamaah." % telat)
	baris.append("Tenaga %d, hati %d, ilmu %d, kepercayaan %d, sisa uang Rp%d." % [Keadaan.ukuran.tenaga, Keadaan.ukuran.hati, Keadaan.ukuran.ilmu, Keadaan.ukuran.kepercayaan, Keadaan.uang])
	await u.ui.ringkasan("Minggu pertamamu di pondok", baris, "Main lagi dari Sabtu")
	hari_selesai.emit("Jumat")
