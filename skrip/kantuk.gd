class_name Kantuk
extends BatangWaktu
## Menahan kantuk di kelas. Makin lelah pemain, makin sempit bagian hijaunya.

const KALI := 4

var melek := 0
var _ditekan := false


## Mengembalikan benar kalau pemain tetap terjaga.
static func jalankan(u: Utama) -> bool:
	var k := Kantuk.new()
	k.pasang(u.ui)
	var tekan := func(): k._ditekan = true
	u.ui.aksi.connect(tekan)
	var lebar: float = 0.16 + 0.2 * Keadaan.ukuran.tenaga / 50.0
	for n in KALI:
		k.judul = "Tahan kantuk, %d dari %d" % [n + 1, KALI]
		var awal := randf_range(0.2, 0.9 - lebar)
		k.hijau = Vector2(awal, awal + lebar)
		k._ditekan = false
		u.ui.atur_aksi("Melek!")
		var waktu := 0.0
		while not k._ditekan and waktu < 4.0:
			waktu += k.get_process_delta_time()
			k.fase = pingpong(waktu * 0.75, 1.0)
			if not u.ui.pemilih.is_null() and k.kena():
				k._ditekan = u.ui.pemilih.call("Melek!", []) == 0
			await k.get_tree().process_frame
		u.ui.atur_aksi("")
		if k._ditekan and k.kena():
			k.melek += 1
			k.judul = "Masih melek"
		else:
			k.judul = "Kepalamu terangguk"
		await u.jeda(0.6)
	u.ui.aksi.disconnect(tekan)
	k.queue_free()
	return k.melek >= KALI - 1
