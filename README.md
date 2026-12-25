# Santri Simulator

Game simulasi kehidupan santri di pondok pesantren modern pada akhir 1990-an. Pixel art 2D, gratis, untuk Android.

**Status:** prototipe satu hari, dari bangun sebelum Subuh sampai tidur. Belum ada suara.

## Memainkan

Buka folder ini dengan [Godot 4.8](https://godotengine.org/download), lalu tekan F5.

- **Ponsel:** geser jari untuk berjalan, tekan tombol kuning untuk beraksi.
- **Komputer:** tombol panah atau WASD, lalu Enter atau Spasi.

## Mencoba uji gaya

```bash
python3 -m http.server 8000
# buka http://localhost:8000/uji-gaya/
```

## Membuat ulang gambar

```bash
pip install pillow
python3 tools/buat_gambar.py
```

## Dokumentasi

- [Alur permainan](docs/domain/business-flow.md)
- [Istilah dan nama di kode](docs/domain/glossary.md)
- [Keputusan teknis](docs/adr/)

Lisensi belum ditentukan.
