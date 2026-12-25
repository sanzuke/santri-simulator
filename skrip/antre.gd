class_name Antre
extends RefCounted
## Permainan kecil antre kamar mandi. Setiap orang di depan memakan waktu 6 menit.

const PINTU := Vector2(144, 74)
const MENIT_PER_ORANG := 6

var u: Utama
var depan: Array[Tokoh] = []


func _init(utama: Utama) -> void:
	u = utama


func _tempat(urutan: int) -> Vector2:
	return Vector2(144, 94 + urutan * 24)


func mainkan() -> void:
	depan = [u.tambah("ketua-santai", _tempat(0), Vector2.UP), u.tambah("rizal", _tempat(1), Vector2.UP), u.tambah("pemain", _tempat(2), Vector2.UP)]
	var andi := u.tambah("andi", _tempat(4), Vector2.UP)
	await u.pemain.jalan_ke(_tempat(3))
	u.pemain.hadap(PINTU)
	await u.ui.bicara("", "", "", "Kalau antrean bergerak, tekan Maju. Kalau melamun, ada yang menyelip.")
	var putaran := 0
	var diselip := false
	while not depan.is_empty():
		u.ui.atur_tugas("%d orang lagi di depanmu" % depan.size())
		await u.jeda(randf_range(0.9, 2.0))
		var masuk: Tokoh = depan.pop_front()
		await masuk.jalan_ke(PINTU, 80.0)
		masuk.queue_free()
		Keadaan.tambah_menit(MENIT_PER_ORANG)
		for i in depan.size():
			depan[i].jalan_ke(_tempat(i), 80.0)
		if await u.ui.ketuk_cepat("Maju!", 1.5):
			await u.pemain.jalan_ke(_tempat(depan.size()), 90.0)
		elif not diselip:
			diselip = true
			await _diselip()
		else:
			await u.pemain.jalan_ke(_tempat(depan.size()), 90.0)
		u.pemain.hadap(PINTU)
		andi.jalan_ke(_tempat(depan.size() + 1), 90.0)
		putaran += 1
		if putaran == 1:
			await _minta_sampo()
		elif putaran == 2:
			await _mau_menyalip(andi)
	u.ui.atur_tugas("")
	await u.pemain.jalan_ke(PINTU, 80.0)
	Keadaan.tambah_menit(5)


func _penyelip() -> Tokoh:
	var t := u.tambah("asep", _tempat(depan.size()) + Vector2(60, 6), Vector2.LEFT)
	await t.jalan_ke(_tempat(depan.size()), 110.0)
	t.hadap(PINTU)
	return t


func _diselip() -> void:
	depan.append(await _penyelip())
	Keadaan.ubah("hati", -2)
	await u.ui.bicara("asep", "senyum", "Asep", "Melamun, ya? Aku duluan!")


func _minta_sampo() -> void:
	var p := await u.ui.pilih("andi", "kaget", "Andi", "Sampoku habis. Boleh minta sedikit?", ["Boleh, pakai saja.", "Bilang tidak punya."])
	if p == 0:
		Keadaan.persediaan -= 1
		Keadaan.ubah("hati", 4)
		Keadaan.ubah("kepercayaan", 5)
		Keadaan.catat("Kamu berbagi sampo dengan Andi.")
		await u.ui.bicara("andi", "senyum", "Andi", "Makasih! Nanti kalau punyamu habis, gantian.")
	else:
		Keadaan.ubah("kepercayaan", -5)
		Keadaan.catat("Kamu bilang tidak punya sampo, padahal ada di gayungmu.")
		await u.ui.bicara("andi", "tegas", "Andi", "Lho, itu di gayungmu apa?")


func _mau_menyalip(andi: Tokoh) -> void:
	if depan.is_empty():
		return
	var asep := u.tambah("asep", _tempat(depan.size()) + Vector2(62, 4), Vector2.LEFT)
	await asep.jalan_ke(_tempat(depan.size()) + Vector2(24, 0), 100.0)
	asep.hadap(u.pemain.position)
	var p := await u.ui.pilih("asep", "senyum", "Asep", "Aku di depanmu, ya. Sebentar saja, kok!", ["Tegur: antre di belakang, Sep.", "Biarkan saja.", "Ikut menyalip bersama Asep."])
	match p:
		0:
			Keadaan.ubah("kepercayaan", 3)
			Keadaan.catat("Kamu menegur Asep yang mau menyalip.")
			await u.ui.bicara("asep", "kaget", "Asep", "Iya, iya. Galak amat pagi-pagi.")
			await asep.jalan_ke(andi.position + Vector2(24, 0), 90.0)
		1:
			Keadaan.ubah("hati", -3)
			Keadaan.catat("Kamu membiarkan Asep menyalip antrean.")
			u.pemain.jalan_ke(_tempat(depan.size() + 1), 90.0)
			await asep.jalan_ke(_tempat(depan.size()), 90.0)
			depan.append(asep)
			u.pemain.hadap(PINTU)
		2:
			Keadaan.ubah("kepercayaan", -8)
			Keadaan.catat("Kamu ikut menyalip antrean bersama Asep.")
			var tersalip: Tokoh = depan.pop_front()
			await tersalip.jalan_ke(tersalip.position + Vector2(-30, 0), 70.0)
			tersalip.hadap(u.pemain.position)
			await u.ui.bicara("rizal", "tegas", "Rizal", "Hei! Antre, dong!")
			await u.pemain.jalan_ke(_tempat(0), 90.0)
