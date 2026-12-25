class_name Basket
extends BatangWaktu
## Lima lemparan bebas ke ring. Bagian hijau mengecil karena jaraknya makin jauh.

const LEMPARAN := 5
const RING := Vector2(517, 180)
const LUBANG := RING + Vector2(0, -36)

var u: Utama
var masuk := 0
var ditekan := false


static func jalankan(utama: Utama) -> int:
	var b := Basket.new()
	b.u = utama
	b.pasang(utama.ui)
	utama.ui.aksi.connect(b._tekan)
	await b._mainkan()
	utama.ui.aksi.disconnect(b._tekan)
	b.queue_free()
	return b.masuk


func _tekan() -> void:
	ditekan = true


func _mainkan() -> void:
	var bola := Sprite2D.new()
	bola.texture = load("res://assets/gambar/bola-basket.png")
	bola.z_index = 5
	u.lokasi.add_child(bola)
	for n in LEMPARAN:
		await u.pemain.jalan_ke(Vector2(517 + [0, -24, 24, -12, 12][n], 206 + n * 8))
		u.pemain.hadap(RING)
		bola.position = u.pemain.position + Vector2(8, -14)
		var lebar := 0.26 - n * 0.03
		hijau = Vector2(0.72 - lebar / 2, 0.72 + lebar / 2)
		judul = "Lemparan %d, masuk %d" % [n + 1, masuk]
		pesan = ""
		ditekan = false
		u.ui.atur_aksi("Lempar!")
		var waktu := 0.0
		while not ditekan:
			waktu += get_process_delta_time() * (0.8 + n * 0.08)
			fase = pingpong(waktu, 1.0)
			if not u.ui.pemilih.is_null() and kena():
				ditekan = true
			await get_tree().process_frame
		u.ui.atur_aksi("")
		var tepat := kena()
		await _terbang(bola, LUBANG if tepat else LUBANG + Vector2(12 if fase > 0.72 else -12, -6), 34.0, 0.6)
		if tepat:
			masuk += 1
			pesan = "Masuk!"
		else:
			pesan = "Kena ring"
		judul = "Lemparan %d, masuk %d" % [n + 1, masuk]
		await _terbang(bola, RING + Vector2(0 if tepat else 30, 14), 0.0 if tepat else 12.0, 0.4)
		await u.jeda(0.4)
	bola.queue_free()


func _terbang(bola: Sprite2D, ke: Vector2, tinggi: float, lama: float) -> void:
	var dari := bola.position
	var t := 0.0
	while t < 1.0:
		t = minf(1.0, t + get_process_delta_time() / lama)
		bola.position = dari.lerp(ke, t) - Vector2(0, sin(t * PI) * tinggi)
		await get_tree().process_frame
