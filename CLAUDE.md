# Santri Simulator

Game simulasi kehidupan santri, pixel art 2D tampak atas, Android lebih dulu. Dikerjakan satu programmer.

## Stack

- Godot 4.8 dengan GDScript (proyek Godot belum dibuat)
- Python 3 dan Pillow untuk membuat gambar

## Perintah

```bash
python3 tools/buat_gambar.py     # buat ulang assets/gambar
python3 -m http.server 8000      # lalu buka /uji-gaya/
```

## Dokumentasi

- Alur permainan: @docs/domain/business-flow.md
- Istilah domain: @docs/domain/glossary.md
- Keputusan arsitektur: lihat `docs/adr/`, baca yang statusnya Accepted

## Konvensi

- Dokumentasi, dialog, dan pesan commit memakai Bahasa Indonesia.
- Jangan edit PNG di `assets/gambar` langsung. Ubah `tools/buat_gambar.py`, lalu jalankan ulang, karena hasilnya akan tertimpa.
- Petak 16 px. Bingkai tokoh 24x36 px: baris bawah, samping, atas; 4 langkah per baris. Arah kiri dibuat dengan mencerminkan gambar samping.

## Aturan isi

- Rokok tidak boleh muncul dalam gambar maupun teks. Baca ADR-0003.
- Ayat, hadis, dan doa tidak pernah diketik ulang atau dibuat AI, dan harus diperiksa ustadz sebelum rilis.
- Ibadah tidak diberi angka pahala atau tingkat iman.
- Repo ini publik: jangan menulis nama asli pondok, orang, atau cerita pribadi.

## Aturan kerja

- Ketika mengambil keputusan arsitektur atau teknologi, tulis ADR di `docs/adr/` sebelum implementasi.
- Jangan edit ADR lama. Kalau digantikan, buat ADR baru dan ubah status yang lama jadi `Superseded by ADR-XXXX`.
- Kalau alur permainan berubah, perbarui `docs/domain/business-flow.md` di PR yang sama.
