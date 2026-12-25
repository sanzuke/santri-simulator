extends Node
## Keadaan pemain dan simpanannya. Dipakai semua skrip lewat autoload `Keadaan`.
## Semua yang memengaruhi kegiatan berikutnya harus ada di sini supaya ikut tersimpan. Baca ADR-0005.

signal berubah

## Naikkan kalau urutan kegiatan di minggu.gd atau isi simpanan berubah.
const VERSI := 1
const AWAL := {"tenaga": 80, "hati": 50, "ilmu": 10, "kepercayaan": 50}

var berkas := "user://simpanan.json"
var ukuran: Dictionary = AWAL.duplicate()
var uang := 5000
## Persediaan sampo dan pasta gigi.
var persediaan := 2
var hari := "Sabtu"
var menit := 4 * 60
## Nomor kegiatan di Minggu.KEGIATAN.
var langkah := 0
## Akibat pilihan yang baru terasa di kegiatan lain, misalnya {"begadang": true}.
var tanda: Dictionary = {}
var catatan: Array[String] = []
## Kalimat yang paling diingat dari setiap hari, untuk catatan akhir minggu.
var kenangan: Array[String] = []


func mulai_ulang() -> void:
	ukuran = AWAL.duplicate()
	uang = 5000
	persediaan = 2
	langkah = 0
	tanda = {}
	catatan = []
	kenangan = []
	atur_jam(4, 0, "Sabtu")


func ubah(nama: String, selisih: int) -> void:
	ukuran[nama] = clampi(ukuran[nama] + selisih, 0, 100)
	berubah.emit()


func bayar(jumlah: int) -> void:
	uang = maxi(0, uang - jumlah)
	berubah.emit()


func atur_jam(jam: int, m: int, hari_baru := hari) -> void:
	hari = hari_baru
	menit = jam * 60 + m
	berubah.emit()


func tambah_menit(m: int) -> void:
	menit += m
	berubah.emit()


func jam() -> String:
	return "%02d.%02d" % [menit / 60, menit % 60]


## `diingat` untuk kejadian yang ikut muncul di catatan akhir minggu.
func catat(kalimat: String, diingat := false) -> void:
	catatan.append(kalimat)
	if diingat:
		kenangan.append("%s: %s" % [hari, kalimat])


func ke_kamus() -> Dictionary:
	return {"versi": VERSI, "ukuran": ukuran, "uang": uang, "persediaan": persediaan, "hari": hari, "menit": menit,
		"langkah": langkah, "tanda": tanda, "catatan": catatan, "kenangan": kenangan}


func simpan() -> void:
	var sementara := berkas + ".baru"
	var f := FileAccess.open(sementara, FileAccess.WRITE)
	if not f:
		push_warning("Tidak bisa menyimpan: %s" % error_string(FileAccess.get_open_error()))
		return
	f.store_string(JSON.stringify(ke_kamus()))
	f.close()
	DirAccess.rename_absolute(sementara, berkas)


## Isi simpanan, atau kosong kalau tidak ada, rusak, atau dari versi lain.
func baca_simpanan() -> Dictionary:
	if not FileAccess.file_exists(berkas):
		return {}
	var isi: Variant = JSON.parse_string(FileAccess.get_file_as_string(berkas))
	if isi is Dictionary and isi.get("versi") == VERSI and isi.has_all(ke_kamus().keys()):
		return isi
	return {}


func pasang(isi: Dictionary) -> void:
	for n in AWAL:
		ukuran[n] = int(isi.ukuran[n])
	uang = int(isi.uang)
	persediaan = int(isi.persediaan)
	langkah = int(isi.langkah)
	tanda = isi.tanda
	for n in tanda:
		if tanda[n] is float:  # JSON tidak membedakan bilangan bulat
			tanda[n] = int(tanda[n])
	catatan.assign(isi.catatan)
	kenangan.assign(isi.kenangan)
	hari = isi.hari
	menit = int(isi.menit)
	berubah.emit()


func hapus_simpanan() -> void:
	if FileAccess.file_exists(berkas):
		DirAccess.remove_absolute(berkas)
