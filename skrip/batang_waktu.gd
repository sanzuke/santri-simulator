class_name BatangWaktu
extends Control
## Batang dengan penanda bergerak. Pemain menekan tombol saat penanda ada di bagian hijau.

var judul := ""
var pesan := ""
var fase := 0.0
var hijau := Vector2(0.55, 0.95)


func pasang(ui: Antarmuka) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.akar.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func kena() -> bool:
	return fase > hijau.x and fase < hijau.y


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var huruf: Font = Antarmuka.TEBAL
	var r := Rect2(size.x / 2 - 90, 46, 180, 52)
	draw_rect(r.grow(2), Antarmuka.TINTA)
	draw_rect(r, Antarmuka.KERTAS)
	draw_string(huruf, r.position + Vector2(8, 18), judul, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Antarmuka.TINTA)
	draw_string(huruf, r.position + Vector2(0, 18), pesan, HORIZONTAL_ALIGNMENT_RIGHT, 172, 10, Color("8c2f3d"))
	var batang := Rect2(r.position + Vector2(8, 28), Vector2(164, 14))
	draw_rect(batang, Color("cfc7b8"))
	draw_rect(Rect2(batang.position + Vector2(164 * hijau.x, 0), Vector2(164 * (hijau.y - hijau.x), 14)), Color("4c9a6a"))
	draw_rect(Rect2(batang.position + Vector2(164 * fase - 2, -3), Vector2(4, 20)), Antarmuka.TINTA)
