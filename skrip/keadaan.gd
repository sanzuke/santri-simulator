extends Node
## Keadaan pemain selama satu hari. Dipakai semua skrip lewat autoload `Keadaan`.

signal berubah

const AWAL := {"tenaga": 80, "hati": 50, "ilmu": 10, "kepercayaan": 50}

var ukuran: Dictionary = AWAL.duplicate()
var uang := 5000
var persediaan := 2
var hari := "Kamis"
var menit := 20 * 60
var catatan: Array[String] = []


func mulai_ulang() -> void:
	ukuran = AWAL.duplicate()
	uang = 5000
	persediaan = 2
	atur_jam(20, 0, "Kamis")
	catatan.clear()
	berubah.emit()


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


func catat(kalimat: String) -> void:
	catatan.append(kalimat)
