class_name Sidak
extends Node2D
## Menyelinap dari gerbang ke asrama tanpa terkena sorot senter ustadz.

signal selesai(lolos: bool)

const JANGKAUAN := 84.0
const LEBAR := 0.42
const TUJUAN := Vector2(104, 106)
const RUTE := [
	[Vector2(126, 133), Vector2(366, 133)],
	[Vector2(250, 226), Vector2(250, 158), Vector2(384, 196)],
]

var u: Utama
var teman: Tokoh
var penjaga: Array[Tokoh] = []
var arah: Array[Vector2] = []
var langkah: Array[int] = []
var jejak: Array[Vector2] = []
var terlihat := 0.0
var usai := false


static func jalankan(utama: Utama, kawan: Tokoh) -> bool:
	var s := Sidak.new()
	s.u = utama
	s.teman = kawan
	s.z_index = 5
	var bahan := CanvasItemMaterial.new()
	bahan.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = bahan
	utama.lokasi.add_child(s)
	utama.sibuk = false
	utama.ui.atur_tugas("Ke asrama, hindari senter")
	var lolos: bool = await s.selesai
	utama.sibuk = true
	utama.pemain.diam()
	utama.ui.atur_tugas("")
	return lolos


func _ready() -> void:
	for r in RUTE:
		penjaga.append(u.tambah("ustadz", r[0]))
		arah.append(Vector2.RIGHT)
		langkah.append(1)


func _physics_process(delta: float) -> void:
	if usai:
		return
	var kena := false
	for i in penjaga.size():
		var p := penjaga[i]
		var titik: Vector2 = RUTE[i][langkah[i]]
		if p.position.distance_to(titik) < 2.0:
			langkah[i] = (langkah[i] + 1) % RUTE[i].size()
		else:
			var ke := p.position.direction_to(titik)
			p.gerak(ke, 30.0, delta)
			arah[i] = arah[i].slerp(ke, minf(1.0, delta * 3.0)) if arah[i].dot(ke) > -0.98 else arah[i].rotated(delta * 3.0)
		kena = kena or _sorot(p, arah[i])
	jejak.append(u.pemain.position)
	if jejak.size() > 22:
		var ke: Vector2 = jejak.pop_front()
		if teman.position.distance_to(ke) > 0.3:
			teman.hadap(ke)
			teman.langkah(delta)
		else:
			teman.diam()
		teman.position = ke
	terlihat = clampf(terlihat + (delta * 2.2 if kena else -delta), 0.0, 1.0)
	queue_redraw()
	if terlihat >= 1.0:
		_akhiri(false)
	elif u.pemain.position.distance_to(TUJUAN) < 14.0:
		_akhiri(true)


func _akhiri(lolos: bool) -> void:
	usai = true
	for p in penjaga:
		p.diam()
	teman.diam()
	selesai.emit(lolos)


func _sorot(p: Tokoh, ke: Vector2) -> bool:
	var jarak := u.pemain.position - p.position
	if jarak.length() > JANGKAUAN or (jarak.length() > 14.0 and absf(ke.angle_to(jarak)) > LEBAR):
		return false
	var sinar := PhysicsRayQueryParameters2D.create(p.position, u.pemain.position, 4)
	return get_world_2d().direct_space_state.intersect_ray(sinar).is_empty()


func _draw() -> void:
	for i in penjaga.size():
		var asal := penjaga[i].position + Vector2(0, -8)
		for lapis in 3:
			var titik := PackedVector2Array([asal])
			var jauh := JANGKAUAN * (1.0 - lapis * 0.24)
			for k in 9:
				titik.append(asal + arah[i].rotated(lerpf(-LEBAR, LEBAR, k / 8.0)) * jauh)
			draw_colored_polygon(titik, Color(0.42, 0.36, 0.16) if terlihat < 0.05 else Color(0.6, 0.25, 0.12))
