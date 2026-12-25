class_name CahayaTV
extends Node2D
## Cahaya layar TV yang berkedip pelan, dipakai saat gelap.

var _waktu := 0.0
var _terang := 0.3


func _init() -> void:
	position = Vector2(140, 23)
	z_index = 3
	material = CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD


func _process(delta: float) -> void:
	_waktu -= delta
	if _waktu <= 0.0:
		_waktu = randf_range(0.15, 0.6)
		_terang = randf_range(0.22, 0.38)
		queue_redraw()


func _draw() -> void:
	var warna := Color(0.45, 0.65, 0.9) * _terang
	draw_rect(Rect2(-13, -10, 26, 21), warna * 2.0)
	for l in 3:
		var lebar := 40.0 + l * 34.0
		draw_colored_polygon(PackedVector2Array([Vector2(-16, 14), Vector2(16, 14), Vector2(lebar, 80 + l * 34), Vector2(-lebar, 80 + l * 34)]), warna * 0.45)
