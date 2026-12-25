class_name Tokoh
extends CharacterBody2D
## Tokoh dengan lembar gambar 4 langkah x 3 arah (bawah, samping, atas).
## Posisi node adalah titik kaki.

const UKURAN := Vector2(24, 36)
const TINGGI_DUDUK := 28.0

var gambar := Sprite2D.new()
var hitungan := 0.0
var tinggi := UKURAN.y
## Kolom langkah dan baris arah. Memakai region yang dijepit supaya bingkai tetangga tidak ikut tergambar saat diperbesar.
var bingkai := Vector2i.ZERO:
	set(nilai):
		bingkai = nilai
		gambar.region_rect = Rect2(Vector2(nilai) * UKURAN, Vector2(UKURAN.x, tinggi))


static func buat(lembar: String, di: Vector2, pemain := false) -> Tokoh:
	var t := Tokoh.new()
	t.name = lembar
	t.position = di
	t.ganti_pakaian(lembar)
	t.gambar.region_enabled = true
	t.gambar.region_filter_clip_enabled = true
	t.bingkai = Vector2i.ZERO
	t.gambar.offset = Vector2(0, -16)
	t.add_child(t.gambar)
	var bentuk := CollisionShape2D.new()
	bentuk.shape = RectangleShape2D.new()
	bentuk.shape.size = Vector2(10, 5)
	bentuk.position = Vector2(0, -2)
	t.add_child(bentuk)
	t.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	t.collision_layer = 0
	t.collision_mask = 1 if pemain else 0
	return t


func ganti_pakaian(lembar: String) -> void:
	gambar.texture = load("res://assets/gambar/%s.png" % lembar)


func _draw() -> void:
	draw_rect(Rect2(-7, -1, 14, 3), Color(0.17, 0.12, 0.16, 0.35))


func gerak(arah: Vector2, kecepatan: float, delta: float) -> void:
	if arah.length() < 0.15:
		diam()
		return
	velocity = arah.limit_length(1.0) * kecepatan
	move_and_slide()
	hadap(position + arah)
	langkah(delta)


func langkah(delta: float) -> void:
	hitungan += delta * 7.0
	bingkai.x = (1 + int(hitungan)) % 4


## Duduk bersila: kaki tidak digambar dan badan turun ke lantai.
func duduk() -> void:
	tinggi = TINGGI_DUDUK
	gambar.offset.y = -TINGGI_DUDUK / 2.0
	bingkai = bingkai


func diam() -> void:
	velocity = Vector2.ZERO
	hitungan = 0.0
	bingkai.x = 0


func hadap(titik: Vector2) -> void:
	var d := titik - position
	if absf(d.x) > absf(d.y):
		bingkai.y = 1
		gambar.flip_h = d.x < 0
	else:
		bingkai.y = 2 if d.y < 0 else 0
		gambar.flip_h = false


## Berjalan lurus tanpa memeriksa tabrakan, untuk adegan yang sudah diatur.
func jalan_ke(titik: Vector2, kecepatan := 60.0) -> void:
	hadap(titik)
	while is_inside_tree() and position.distance_to(titik) > 1.0:
		var delta := get_process_delta_time()
		position = position.move_toward(titik, kecepatan * delta)
		langkah(delta)
		await get_tree().process_frame
	diam()
