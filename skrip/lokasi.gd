class_name Lokasi
extends Node2D
## Satu tempat: gambar latar, bagian yang padat, dan pohon.

const BANGKU: Array[Rect2] = [Rect2(24, 98, 37, 15), Rect2(90, 98, 37, 15), Rect2(162, 98, 37, 15), Rect2(228, 98, 37, 15),
	Rect2(24, 146, 37, 15), Rect2(90, 146, 37, 15), Rect2(162, 146, 37, 15), Rect2(228, 146, 37, 15)]
const DATA := {
	"kamar": {
		"padat": [Rect2(8, 0, 272, 69), Rect2(12, 79, 36, 54), Rect2(12, 139, 36, 54), Rect2(240, 79, 36, 54),
			Rect2(240, 139, 36, 54), Rect2(232, 48, 46, 25), Rect2(54, 164, 23, 18), Rect2(210, 182, 27, 17)],
		"pohon": [], "tepi": Color("3f7359")},
	"halaman": {
		"padat": [Rect2(16, 0, 176, 97), Rect2(284, 0, 152, 105), Rect2(18, 176, 108, 57), Rect2(128, 214, 17, 21), Rect2(136, 100, 45, 20), Rect2(196, 0, 88, 99), Rect2(454, 0, 134, 101),
			Rect2(0, 268, 228, 14), Rect2(254, 268, 386, 14), Rect2(598, 0, 42, 320), Rect2(0, 282, 222, 38), Rect2(258, 282, 382, 38), Rect2(314, 254, 40, 12)],
		"pohon": [Vector2(214, 120), Vector2(140, 176), Vector2(420, 156), Vector2(186, 264), Vector2(296, 262), Vector2(418, 240), Vector2(16, 150), Vector2(444, 122), Vector2(566, 148), Vector2(428, 200)],
		"tepi": Color("6f9f4f")},
	"masjid": {
		"padat": [Rect2(8, 0, 272, 62), Rect2(12, 50, 42, 42), Rect2(178, 34, 18, 30), Rect2(244, 52, 31, 24), Rect2(74, 136, 17, 17), Rect2(202, 136, 17, 17)],
		"pohon": [], "tepi": Color("3f7359")},
	"kelas": {
		"padat": [Rect2(8, 0, 272, 57), Rect2(214, 56, 49, 19)] + BANGKU,
		"pohon": [], "tepi": Color("4f7d94")},
	"rumah": {
		"padat": [Rect2(8, 0, 272, 57), Rect2(200, 16, 51, 51), Rect2(20, 84, 27, 59), Rect2(242, 84, 27, 59)],
		"pohon": [], "tepi": Color("9c6348")},
	"dapur": {
		"padat": [Rect2(8, 0, 272, 57), Rect2(10, 38, 80, 32), Rect2(194, 42, 82, 30)],
		"pohon": [], "tepi": Color("8f5a3c")},
	"teras": {
		"padat": [Rect2(8, 0, 272, 59), Rect2(116, 36, 56, 32), Rect2(18, 58, 15, 134), Rect2(254, 58, 15, 134), Rect2(0, 186, 112, 22), Rect2(176, 186, 112, 22)],
		"pohon": [], "tepi": Color("7fb05b")},
	"kamar-mandi": {
		"padat": [Rect2(8, 0, 272, 73), Rect2(10, 150, 37, 41), Rect2(247, 72, 28, 22), Rect2(235, 172, 17, 19)],
		"pohon": [], "tepi": Color("6f7686")},
}

var ukuran := Vector2.ZERO
var padat: Array[Rect2] = []


static func buat(nama: String, waktu: String) -> Lokasi:
	var l := Lokasi.new()
	l.name = nama
	l.y_sort_enabled = true
	var data: Dictionary = DATA[nama]
	RenderingServer.set_default_clear_color(data.tepi * l._warna(waktu))
	if nama == "kamar":
		var luar := Sprite2D.new()
		luar.texture = load("res://assets/gambar/sawah.png")
		luar.region_enabled = true
		luar.region_rect = Rect2(68 * {"pagi": 0, "sore": 1}.get(waktu, 2), 0, 68, 34)
		luar.centered = false
		luar.position = Vector2(111, 10)
		luar.z_index = -2
		l.add_child(luar)
	var latar := Sprite2D.new()
	latar.texture = load("res://assets/gambar/%s.png" % nama)
	latar.centered = false
	latar.z_index = -1
	l.ukuran = latar.texture.get_size()
	l.add_child(latar)
	for r: Rect2 in data.padat:
		l._tambah_padat(r, 1 | 4)
	for p: Vector2 in data.pohon:
		l._tambah_padat(Rect2(p - Vector2(5, 5), Vector2(10, 6)), 1)
		l._tambah_padat(Rect2(p - Vector2(12, 8), Vector2(24, 9)), 4)
		var pohon := Sprite2D.new()
		pohon.texture = load("res://assets/gambar/pohon.png")
		pohon.centered = false
		pohon.offset = Vector2(-24, -56)
		pohon.position = p
		l.add_child(pohon)
	var u := l.ukuran
	if nama == "halaman":
		var koperasi := Sprite2D.new()
		koperasi.texture = load("res://assets/gambar/koperasi.png")
		koperasi.centered = false
		koperasi.offset = Vector2(-24, -46)
		koperasi.position = Vector2(334, 266)
		l.add_child(koperasi)
		for r in [Rect2(-8, 0, 12, u.y), Rect2(0, u.y - 4, u.x, 12)]:
			l._tambah_padat(r, 1)
	else:
		for r in [Rect2(-4, 0, 14, u.y), Rect2(u.x - 10, 0, 14, u.y), Rect2(0, 199, 130, 12), Rect2(158, 199, 130, 12), Rect2(0, 206, u.x, 12)]:
			l._tambah_padat(r, 1)
	var cahaya := CanvasModulate.new()
	cahaya.color = l._warna(waktu)
	l.add_child(cahaya)
	return l


func _warna(waktu: String) -> Color:
	return {"subuh": Color("7482b8"), "pagi": Color.WHITE, "sore": Color("ffd0a0"), "senja": Color("a583a0"), "malam": Color("7a85bc")}[waktu]


## Lapisan 1 menahan langkah, lapisan 4 menahan cahaya senter.
func _tambah_padat(r: Rect2, lapisan: int) -> void:
	if lapisan & 1:
		padat.append(r)
	var badan := StaticBody2D.new()
	badan.collision_layer = lapisan
	badan.collision_mask = 0
	var bentuk := CollisionShape2D.new()
	bentuk.shape = RectangleShape2D.new()
	bentuk.shape.size = r.size
	badan.position = r.get_center()
	badan.add_child(bentuk)
	add_child(badan)
