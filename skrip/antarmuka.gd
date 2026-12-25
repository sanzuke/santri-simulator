class_name Antarmuka
extends CanvasLayer
## Semua yang tampil di atas dunia: status, tugas, dialog, pilihan, joystick, dan tombol aksi.

signal lanjut
signal dipilih(nomor: int)
signal aksi

const TEBAL: Font = preload("res://assets/huruf/nunito-latin-700-normal.woff2")
const TINTA := Color("2b1e2a")
const KERTAS := Color("f7f1e0")
const KUNING := Color("e8c65a")
const MINT := Color("b9dcc0")
## Milidetik sebelum pilihan bisa ditekan, supaya ketukan dialog sebelumnya tidak ikut memilih.
const JEDA_PILIHAN := 350
const EKSPRESI := ["senyum", "sedih", "kaget", "tegas"]

## Diisi pengujian otomatis: fungsi yang memilih jawaban. Kosong saat dimainkan orang.
var pemilih: Callable
var joystick := Vector2.ZERO

var _judul: Font = load("res://assets/huruf/baloo-2-latin-700-normal.woff2")
var _tebal: Font = TEBAL
var _arab: Font = load("res://assets/huruf/amiri-arabic-400-normal.woff2")
var _jari := -1
var _tanya_keluar: ColorRect
var _pusat := Vector2.ZERO
var _status := PanelContainer.new()

@onready var akar := Control.new()
@onready var jam := Label.new()
@onready var tugas := Label.new()
@onready var ukuran := HBoxContainer.new()
@onready var panel := PanelContainer.new()
@onready var potret := TextureRect.new()
@onready var nama := Label.new()
@onready var teks := Label.new()
@onready var kotak_pilihan := VBoxContainer.new()
@onready var tombol := Button.new()
@onready var penangkap := Button.new()
@onready var tirai := ColorRect.new()
@onready var tulisan_tirai := Label.new()
@onready var lingkar := Control.new()


func _ready() -> void:
	var tema := Theme.new()
	tema.default_font = load("res://assets/huruf/nunito-latin-400-normal.woff2")
	tema.default_font_size = 11
	tema.set_color("font_color", "Label", TINTA)
	for keadaan in ["normal", "hover", "pressed", "focus", "disabled"]:
		var warna: Color = {"hover": KUNING, "pressed": Color("d0ac40")}.get(keadaan, MINT)
		tema.set_stylebox(keadaan, "Button", _kotak(warna, 5))
	for w in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		tema.set_color(w, "Button", TINTA)
	tema.set_font("font", "Button", _tebal)
	akar.theme = tema
	akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(akar)
	akar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_susun_status()
	_susun_tombol()
	_susun_dialog()
	_susun_tombol_suara()
	_susun_tirai()
	get_viewport().size_changed.connect(_hindari_lubang_kamera)
	_hindari_lubang_kamera()
	Keadaan.berubah.connect(_perbarui)
	_perbarui()


## Menggeser tampilan supaya tidak tertutup lubang kamera dan sudut layar ponsel.
func _hindari_lubang_kamera() -> void:
	if not OS.has_feature("mobile") or OS.has_feature("web"):
		return
	var layar := Vector2(DisplayServer.window_get_size())
	var aman := DisplayServer.get_display_safe_area()
	if layar.x <= 0.0 or aman.size.x <= 0:
		return
	var skala := get_viewport().get_visible_rect().size / layar
	akar.offset_left = maxf(0.0, aman.position.x) * skala.x
	akar.offset_right = -maxf(0.0, layar.x - aman.end.x) * skala.x
	tirai.offset_left = -akar.offset_left
	tirai.offset_right = -akar.offset_right


## Tombol kembali di ponsel: bertanya dulu supaya hari yang sedang dimainkan tidak hilang.
func _notification(apa: int) -> void:
	if apa != NOTIFICATION_WM_GO_BACK_REQUEST:
		return
	if _tanya_keluar:
		_tutup_tanya_keluar()
		return
	lepas_joystick()
	_tanya_keluar = ColorRect.new()
	_tanya_keluar.color = Color(TINTA, 0.6)
	_tanya_keluar.process_mode = Node.PROCESS_MODE_ALWAYS
	_pasang(_tanya_keluar, Control.PRESET_FULL_RECT, Rect2(-akar.offset_left, 0, akar.offset_left - akar.offset_right, 0))
	var k := PanelContainer.new()
	k.add_theme_stylebox_override("panel", _kotak(KERTAS, 10))
	var tengah := CenterContainer.new()
	_tanya_keluar.add_child(tengah)
	tengah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tengah.add_child(k)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	k.add_child(v)
	var l := Label.new()
	l.text = "Keluar dari permainan? Nanti lanjut dari awal kegiatan ini."
	v.add_child(l)
	for isi in [["Lanjut bermain", _tutup_tanya_keluar], ["Keluar", get_tree().quit]]:
		var b := Button.new()
		b.text = isi[0]
		b.custom_minimum_size.y = 30
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(isi[1])
		v.add_child(b)
	get_tree().paused = true


func _tutup_tanya_keluar() -> void:
	get_tree().paused = false
	_tanya_keluar.queue_free()
	_tanya_keluar = null


func _kotak(warna: Color, tepi := 6) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = warna
	k.border_color = TINTA
	k.set_border_width_all(2)
	k.set_content_margin_all(tepi)
	k.anti_aliasing = false
	return k


func _pasang(c: Control, preset: Control.LayoutPreset, geser := Rect2()) -> void:
	akar.add_child(c)
	c.set_anchors_preset(preset)
	c.offset_left = geser.position.x
	c.offset_top = geser.position.y
	c.offset_right = geser.end.x
	c.offset_bottom = geser.end.y


func _susun_status() -> void:
	var kiri := _status
	kiri.add_theme_stylebox_override("panel", _kotak(KERTAS, 4))
	kiri.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pasang(kiri, Control.PRESET_TOP_LEFT, Rect2(6, 6, 0, 0))
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 8)
	kiri.add_child(baris)
	jam.add_theme_font_override("font", _tebal)
	jam.add_theme_font_size_override("font_size", 14)
	baris.add_child(jam)
	ukuran.add_theme_constant_override("separation", 7)
	baris.add_child(ukuran)
	tugas.add_theme_stylebox_override("normal", _kotak(KUNING, 4))
	tugas.add_theme_font_override("font", _tebal)
	tugas.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_pasang(tugas, Control.PRESET_TOP_RIGHT, Rect2(-6, 6, 0, 0))
	tugas.hide()


## Dipasang setelah dialog supaya tetap bisa ditekan saat dialog terbuka.
func _susun_tombol_suara() -> void:
	var suara := Button.new()
	suara.focus_mode = Control.FOCUS_NONE
	suara.custom_minimum_size = Vector2(28, 28)
	suara.add_theme_stylebox_override("hover", _kotak(MINT, 5))
	suara.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	suara.icon = _ikon_suara()
	suara.tooltip_text = "Suara"
	suara.pressed.connect(func():
		Suara.ganti()
		suara.icon = _ikon_suara())
	_pasang(suara, Control.PRESET_TOP_LEFT, Rect2(6, 44, 0, 0))


func _ikon_suara() -> Texture2D:
	return load("res://assets/gambar/suara-%s.png" % ("hidup" if Suara.hidup else "mati"))


func _perbarui() -> void:
	jam.text = Keadaan.hari + " " + Keadaan.jam()
	for anak in ukuran.get_children():
		anak.queue_free()
	for n in ["tenaga", "hati", "kepercayaan"]:
		var kolom := VBoxContainer.new()
		kolom.add_theme_constant_override("separation", 0)
		var l := Label.new()
		l.text = n.capitalize()
		l.add_theme_font_size_override("font_size", 8)
		kolom.add_child(l)
		var batang := ProgressBar.new()
		batang.custom_minimum_size = Vector2(46, 6)
		batang.show_percentage = false
		batang.value = Keadaan.ukuran[n]
		batang.add_theme_stylebox_override("background", _rata(Color("cfc7b8")))
		batang.add_theme_stylebox_override("fill", _rata({"tenaga": Color("e0a030"), "hati": Color("c0453a"), "kepercayaan": Color("2f7a55")}[n]))
		kolom.add_child(batang)
		ukuran.add_child(kolom)
	var uang := Label.new()
	uang.text = "Rp%d" % Keadaan.uang
	uang.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ukuran.add_child(uang)


func _rata(c: Color) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = c
	return k


func _susun_tombol() -> void:
	tombol.custom_minimum_size = Vector2(76, 40)
	tombol.add_theme_font_override("font", _judul)
	tombol.add_theme_font_size_override("font_size", 14)
	tombol.add_theme_stylebox_override("normal", _kotak(KUNING, 5))
	tombol.focus_mode = Control.FOCUS_NONE
	tombol.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tombol.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_pasang(tombol, Control.PRESET_BOTTOM_RIGHT, Rect2(-10, -10, 0, 0))
	tombol.pressed.connect(func(): aksi.emit())
	tombol.hide()
	lingkar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lingkar.draw.connect(func():
		lingkar.draw_circle(Vector2.ZERO, 30, Color(TINTA, 0.35))
		lingkar.draw_arc(Vector2.ZERO, 30, 0, TAU, 40, Color(KERTAS, 0.7), 2)
		lingkar.draw_circle(joystick * 20, 11, KERTAS))
	akar.add_child(lingkar)
	lingkar.hide()


func _susun_dialog() -> void:
	penangkap.flat = true
	penangkap.focus_mode = Control.FOCUS_NONE
	for k in ["normal", "hover", "pressed"]:
		penangkap.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	_pasang(penangkap, Control.PRESET_FULL_RECT)
	penangkap.pressed.connect(func(): lanjut.emit())
	penangkap.hide()
	panel.add_theme_stylebox_override("panel", _kotak(KERTAS, 7))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_pasang(panel, Control.PRESET_BOTTOM_WIDE, Rect2(40, -8, -80, 0))
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 9)
	baris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(baris)
	potret.custom_minimum_size = Vector2(64, 64)
	potret.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	potret.mouse_filter = Control.MOUSE_FILTER_IGNORE
	baris.add_child(potret)
	var kolom := VBoxContainer.new()
	kolom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kolom.add_theme_constant_override("separation", 2)
	kolom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	baris.add_child(kolom)
	nama.add_theme_font_override("font", _judul)
	nama.add_theme_font_size_override("font_size", 14)
	nama.add_theme_color_override("font_color", Color("8c2f3d"))
	kolom.add_child(nama)
	teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	teks.add_theme_font_size_override("font_size", 12)
	kolom.add_child(teks)
	kotak_pilihan.add_theme_constant_override("separation", 4)
	kotak_pilihan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kolom.add_child(kotak_pilihan)
	panel.hide()


func _susun_tirai() -> void:
	tirai.color = Color("1c3a2e")
	_pasang(tirai, Control.PRESET_FULL_RECT)
	tulisan_tirai.add_theme_font_override("font", _judul)
	tulisan_tirai.add_theme_font_size_override("font_size", 22)
	tulisan_tirai.add_theme_color_override("font_color", KERTAS)
	tulisan_tirai.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tulisan_tirai.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tulisan_tirai.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tirai.add_child(tulisan_tirai)
	tulisan_tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func tutup_tirai(tulisan := "") -> void:
	tulisan_tirai.text = tulisan
	tirai.mouse_filter = Control.MOUSE_FILTER_STOP
	tirai.show()
	await create_tween().tween_property(tirai, "modulate:a", 1.0, 0.3).finished


func buka_tirai(tahan := 0.0) -> void:
	await get_tree().create_timer(tahan if pemilih.is_null() else 0.05).timeout
	tirai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	await create_tween().tween_property(tirai, "modulate:a", 0.0, 0.35).finished
	tirai.hide()


func atur_tugas(t: String) -> void:
	tugas.text = t
	tugas.visible = t != ""
	tugas.reset_size()


func atur_aksi(t: String) -> void:
	tombol.text = t
	tombol.visible = t != "" and not panel.visible


func _tampilkan(siapa: String, ekspresi: String, sebutan: String, isi: String) -> void:
	lepas_joystick()
	tombol.hide()
	potret.visible = siapa != ""
	if siapa != "":
		var a := AtlasTexture.new()
		a.atlas = load("res://assets/gambar/potret-%s.png" % siapa)
		a.region = Rect2(EKSPRESI.find(ekspresi) * 64, 0, 64, 64)
		potret.texture = a
	nama.text = sebutan
	nama.visible = sebutan != ""
	teks.text = isi
	for anak in kotak_pilihan.get_children():
		kotak_pilihan.remove_child(anak)
		anak.queue_free()
	panel.show()


func bicara(siapa: String, ekspresi: String, sebutan: String, isi: String) -> void:
	_tampilkan(siapa, ekspresi, sebutan, isi)
	penangkap.show()
	teks.visible_ratio = 0.0
	var ketik := create_tween()
	ketik.tween_property(teks, "visible_ratio", 1.0, isi.length() * 0.018)
	if pemilih.is_null():
		await lanjut
		if ketik.is_running():
			ketik.kill()
			teks.visible_ratio = 1.0
			await lanjut
	else:
		await get_tree().create_timer(0.05).timeout
		ketik.kill()
	teks.visible_ratio = 1.0
	penangkap.hide()
	panel.hide()


func pilih(siapa: String, ekspresi: String, sebutan: String, isi: String, pilihan: Array) -> int:
	_tampilkan(siapa, ekspresi, sebutan, isi)
	teks.visible_ratio = 1.0
	var muncul := Time.get_ticks_msec()
	for i in pilihan.size():
		var b := Button.new()
		b.text = pilihan[i]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 24
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func():
			if Time.get_ticks_msec() - muncul > JEDA_PILIHAN:
				dipilih.emit(i))
		kotak_pilihan.add_child(b)
	if not pemilih.is_null():
		_pilih_otomatis(isi, pilihan)
	var hasil: int = await dipilih
	panel.hide()
	return hasil


func _pilih_otomatis(isi: String, pilihan: Array) -> void:
	await get_tree().create_timer(0.1).timeout
	dipilih.emit(pemilih.call(isi, pilihan))


## Kata Arab ditampilkan besar di atas dialog, memakai huruf Amiri.
func tanya_kata(arab: String, pilihan: Array) -> int:
	var l := Label.new()
	l.text = arab
	l.add_theme_font_override("font", _arab)
	l.add_theme_font_size_override("font_size", 40)
	l.add_theme_stylebox_override("normal", _kotak(KERTAS, 8))
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_pasang(l, Control.PRESET_CENTER_TOP, Rect2(0, 38, 0, 0))
	var hasil: int = await pilih("ustadz", "senyum", "Ustadz", "Apa artinya kata ini?", pilihan)
	l.queue_free()
	return hasil


## Menunggu tombol besar ditekan sebelum waktu habis.
func ketuk_cepat(tulisan: String, detik: float) -> bool:
	atur_aksi(tulisan)
	var hasil := [false]
	var tekan := func(): hasil[0] = true
	aksi.connect(tekan)
	var sisa := detik
	while sisa > 0.0 and not hasil[0]:
		sisa -= get_process_delta_time()
		tombol.modulate = Color.WHITE if fmod(sisa, 0.3) > 0.1 else Color(1.0, 0.8, 0.8)
		if not pemilih.is_null() and sisa < detik * 0.7 and pemilih.call(tulisan, []) == 0:
			hasil[0] = true
		await get_tree().process_frame
	aksi.disconnect(tekan)
	tombol.modulate = Color.WHITE
	atur_aksi("")
	return hasil[0]


func ringkasan(judul: String, baris: Array[String], lanjutnya: String) -> void:
	lepas_joystick()
	atur_tugas("")
	var k := PanelContainer.new()
	k.add_theme_stylebox_override("panel", _kotak(KERTAS, 9))
	k.grow_horizontal = Control.GROW_DIRECTION_BOTH
	k.grow_vertical = Control.GROW_DIRECTION_BOTH
	k.custom_minimum_size.x = 360
	_pasang(k, Control.PRESET_CENTER, Rect2())
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	k.add_child(v)
	var j := Label.new()
	j.text = judul
	j.add_theme_font_override("font", _judul)
	j.add_theme_font_size_override("font_size", 16)
	v.add_child(j)
	var gulung := ScrollContainer.new()
	gulung.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 0)
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gulung.add_child(isi)
	v.add_child(gulung)
	for b in baris:
		var l := Label.new()
		l.text = b
		l.add_theme_font_size_override("font_size", 10)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		isi.add_child(l)
	# Tinggi label baru diketahui setelah satu putaran tata letak.
	await get_tree().process_frame
	gulung.custom_minimum_size.y = minf(isi.get_combined_minimum_size().y, 178)
	var t := Button.new()
	t.text = lanjutnya
	t.custom_minimum_size.y = 26
	v.add_child(t)
	if pemilih.is_null():
		await t.pressed
	else:
		await get_tree().create_timer(0.4).timeout
	k.queue_free()


## Layar judul. `simpanan` adalah keterangan simpanan terakhir, kosong kalau belum ada.
## Mengembalikan benar kalau pemain melanjutkan simpanannya.
func layar_judul(simpanan: String) -> bool:
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = 200
	v.add_theme_constant_override("separation", 6)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BOTH
	_pasang(v, Control.PRESET_CENTER)
	var j := Label.new()
	j.text = "Santri Simulator"
	j.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.add_theme_font_override("font", _judul)
	j.add_theme_font_size_override("font_size", 34)
	j.add_theme_color_override("font_color", KERTAS)
	j.add_theme_color_override("font_outline_color", TINTA)
	j.add_theme_constant_override("outline_size", 8)
	v.add_child(j)
	var pilihan := ["Mulai minggu baru"]
	if simpanan != "":
		pilihan.push_front("Lanjutkan: " + simpanan)
	for i in pilihan.size():
		var b := Button.new()
		b.text = pilihan[i]
		b.custom_minimum_size.y = 34
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func(): dipilih.emit(i))
		v.add_child(b)
	var lanjutkan := false
	while true:
		lanjutkan = await dipilih == 0 and simpanan != ""
		if lanjutkan or simpanan == "":
			break
		v.hide()
		if await pilih("", "", "", "Mulai dari awal? Simpanan yang lama akan hilang.", ["Tidak jadi.", "Ya, mulai dari awal."]) == 1:
			break
		v.show()
	v.queue_free()
	return lanjutkan


func tampilkan_status(tampil: bool) -> void:
	_status.visible = tampil


func lepas_joystick() -> void:
	_jari = -1
	joystick = Vector2.ZERO
	lingkar.hide()


## Godot hanya meneruskan jari pertama ke tombol. Jari berikutnya diperiksa di sini,
## supaya tombol aksi bisa ditekan sambil memegang joystick.
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch and e.pressed and _jari != -1 and e.index != _jari \
			and tombol.visible and tombol.get_global_rect().has_point(e.position):
		get_viewport().set_input_as_handled()
		aksi.emit()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if penangkap.visible:
			lanjut.emit()
		elif tombol.visible:
			aksi.emit()
		return
	# Tetikus diperlakukan sebagai jari nomor 0 supaya joystick bisa dicoba di komputer.
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.device != InputEvent.DEVICE_ID_EMULATION:
		_sentuh(0, e.position, e.pressed)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		_geser(0, e.position)
	elif e is InputEventScreenTouch:
		_sentuh(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag:
		_geser(e.index, e.position)


func _sentuh(jari: int, di: Vector2, tekan: bool) -> void:
	if tekan and _jari == -1 and not panel.visible and not tirai.visible:
		_jari = jari
		_pusat = di
		joystick = Vector2.ZERO
		lingkar.position = di
		lingkar.show()
		lingkar.queue_redraw()
	elif not tekan and jari == _jari:
		lepas_joystick()


func _geser(jari: int, di: Vector2) -> void:
	if jari == _jari:
		joystick = ((di - _pusat) / 24.0).limit_length(1.0)
		lingkar.queue_redraw()
