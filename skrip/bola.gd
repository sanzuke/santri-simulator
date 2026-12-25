class_name Bola
extends Node2D
## Sepak bola 40 detik di lapangan pondok. Pemain menyerang ke gawang kanan.

signal selesai

const LAPANGAN := Rect2(200, 158, 200, 86)
const GAWANG := Vector2(179, 221)
const TENGAH := Vector2(300, 200)
const LAMA := 40.0

var u: Utama
var laju := Vector2.ZERO
var dibawa := false
## Detik sebelum bola bisa dikuasai pemain lagi.
var lepas := 0.0
## Detik sebelum lawan bisa merebut lagi.
var jeda_lawan := 1.0
var arah := Vector2.RIGHT
var sisa := LAMA
var skor := Vector2i.ZERO
var lawan: Tokoh
var kiper_lawan: Tokoh
var kiper: Tokoh


static func jalankan(utama: Utama) -> Vector2i:
	var b := Bola.new()
	b.u = utama
	b.position = TENGAH
	var gambar := Sprite2D.new()
	gambar.texture = load("res://assets/gambar/bola.png")
	gambar.offset = Vector2(0, -4)
	b.add_child(gambar)
	b.lawan = utama.tambah("asep", Vector2(345, 200), Vector2.LEFT)
	b.kiper_lawan = utama.tambah("rizal", Vector2(392, 200), Vector2.LEFT)
	b.kiper = utama.tambah("andi", Vector2(208, 200), Vector2.RIGHT)
	utama.lokasi.add_child(b)
	utama.ui.aksi.connect(b.tendang)
	utama.aksi_khusus = "Tendang"
	utama.sibuk = false
	await b.selesai
	utama.sibuk = true
	utama.aksi_khusus = ""
	utama.ui.aksi.disconnect(b.tendang)
	utama.ui.atur_aksi("")
	utama.ui.atur_tugas("")
	utama.pemain.diam()
	for t: Tokoh in [b.lawan, b.kiper_lawan, b.kiper]:
		t.diam()
	b.queue_free()
	return b.skor


func tendang() -> void:
	if dibawa:
		_lepaskan(arah * 230.0)


func _lepaskan(kecepatan: Vector2) -> void:
	dibawa = false
	lepas = 0.4
	laju = kecepatan


func _physics_process(delta: float) -> void:
	if sisa <= 0.0:
		return
	sisa -= delta
	lepas -= delta
	jeda_lawan -= delta
	u.ui.atur_tugas("Kita %d, lawan %d, sisa %d detik" % [skor.x, skor.y, ceili(maxf(sisa, 0.0))])
	if u.pemain.velocity.length() > 5.0:
		arah = u.pemain.velocity.normalized()
	if dibawa:
		position = (u.pemain.position + arah * 9.0).clamp(LAPANGAN.position, LAPANGAN.end)
	else:
		position += laju * delta
		laju *= exp(-1.0 * delta)
		_periksa_tepi()
		if lepas <= 0.0 and position.distance_to(u.pemain.position) < 11.0:
			dibawa = true
	_gerakkan_lawan(delta)
	if sisa <= 0.0:
		selesai.emit()


func _periksa_tepi() -> void:
	if position.y < LAPANGAN.position.y or position.y > LAPANGAN.end.y:
		position.y = clampf(position.y, LAPANGAN.position.y, LAPANGAN.end.y)
		laju.y *= -0.7
	if position.x > LAPANGAN.position.x and position.x < LAPANGAN.end.x:
		return
	if position.y > GAWANG.x and position.y < GAWANG.y:
		if position.x > TENGAH.x:
			skor.x += 1
		else:
			skor.y += 1
		position = TENGAH
		laju = Vector2.ZERO
		lepas = 0.0
		jeda_lawan = 1.5
		lawan.position = Vector2(345, 200)
	else:
		position.x = clampf(position.x, LAPANGAN.position.x, LAPANGAN.end.x)
		laju.x *= -0.7


func _gerakkan_lawan(delta: float) -> void:
	var jarak := lawan.position.distance_to(position)
	if jarak > 6.0 and jeda_lawan <= 0.0:
		lawan.gerak(lawan.position.direction_to(position), 46.0, delta)
	else:
		lawan.diam()
	if jarak < 10.0 and jeda_lawan <= 0.0:
		jeda_lawan = 1.8
		_lepaskan(position.direction_to(Vector2(200, randf_range(172, 228))) * 170.0)
	for k: Tokoh in [kiper_lawan, kiper]:
		var y := clampf(position.y, GAWANG.x + 2, GAWANG.y)
		if absf(k.position.y - y) > 2.0:
			k.position.y = move_toward(k.position.y, y, 22.0 * delta)
			k.langkah(delta)
		else:
			k.diam()
		if not dibawa and position.distance_to(k.position) < 7.0 and laju.length() > 20.0:
			laju = Vector2(-140 if k == kiper_lawan else 140, randf_range(-70, 70))
