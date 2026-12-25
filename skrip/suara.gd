extends Node
## Musik dan suara lingkungan. Dipakai lewat autoload `Suara`.
## Keduanya selalu berjalan; yang berubah hanya keras pelannya, supaya perpindahan tempat tidak terputus.

const BERKAS := "user://pengaturan.cfg"
const SUNYI := -60.0
## Desibel [musik, sawah malam] untuk tiap waktu di Lokasi.
const TAKARAN := {
	"pagi": [-10.0, SUNYI],
	"sore": [-12.0, SUNYI],
	"senja": [SUNYI, -5.0],
	"malam": [SUNYI, -3.0],
	"subuh": [SUNYI, -6.0],
}
## Di dalam ruangan suara sawah terdengar lebih pelan.
const DI_DALAM := -7.0

var hidup := true
var _musik := _pemutar("res://assets/suara/musik-pagi.ogg")
var _sawah := _pemutar("res://assets/suara/sawah-malam.ogg")
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_musik)
	add_child(_sawah)
	_musik.play()
	_sawah.play()
	var simpanan := ConfigFile.new()
	if simpanan.load(BERKAS) == OK:
		hidup = simpanan.get_value("suara", "hidup", true)
	AudioServer.set_bus_mute(0, not hidup)


func _pemutar(jalur: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(jalur)
	p.stream.loop = true
	p.volume_db = SUNYI
	return p


func atur_waktu(waktu: String, lokasi: String) -> void:
	var takaran: Array = TAKARAN[waktu]
	var musik: float = SUNYI if lokasi == "masjid" else takaran[0]
	var sawah: float = takaran[1]
	if sawah > SUNYI and lokasi not in ["halaman", "teras"]:
		sawah += DI_DALAM
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	_tween.tween_property(_musik, "volume_linear", db_to_linear(musik) if musik > SUNYI else 0.0, 1.5)
	_tween.tween_property(_sawah, "volume_linear", db_to_linear(sawah) if sawah > SUNYI else 0.0, 1.5)


func ganti() -> void:
	hidup = not hidup
	AudioServer.set_bus_mute(0, not hidup)
	var simpanan := ConfigFile.new()
	simpanan.set_value("suara", "hidup", hidup)
	simpanan.save(BERKAS)


func _notification(apa: int) -> void:
	if apa == NOTIFICATION_APPLICATION_PAUSED:
		AudioServer.set_bus_mute(0, true)
	elif apa == NOTIFICATION_APPLICATION_RESUMED:
		AudioServer.set_bus_mute(0, not hidup)
