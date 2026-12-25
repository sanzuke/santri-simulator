# Santri Simulator

Game simulasi kehidupan santri, pixel art 2D tampak atas, Android lebih dulu. Dikerjakan satu programmer.

## Stack

- Godot 4.8 dengan GDScript (perender Compatibility)
- Python 3 dan Pillow untuk membuat gambar

## Perintah

```bash
python3 tools/buat_gambar.py     # buat ulang assets/gambar
python3 -m http.server 8000      # lalu buka /uji-gaya/
godot --path .                   # mainkan
godot --headless --path . --import                      # sekali setelah klon atau menambah gambar
godot --headless --path . -- --otomatis=baik            # mainkan seminggu otomatis: pilihan pertama, film, ke kota
godot --headless --path . -- --otomatis=nakal           # sama: pilihan terakhir, radio, olahraga, terlambat, ketahuan
godot --headless --path . -- --otomatis=baik --dari=Kamis --pulang   # sebagian minggu, pulang ke rumah; ada juga --sampai=Rabu
```

## Dokumentasi

- Alur permainan: @docs/domain/business-flow.md
- Istilah domain: @docs/domain/glossary.md
- Keputusan arsitektur: lihat `docs/adr/`, baca yang statusnya Accepted

## Konvensi

- Dokumentasi, dialog, dan pesan commit memakai Bahasa Indonesia.
- Jangan edit PNG di `assets/gambar` langsung. Ubah `tools/buat_gambar.py`, lalu jalankan ulang, karena hasilnya akan tertimpa.
- Petak 16 px. Bingkai tokoh 24x36 px: baris bawah, samping, atas; 4 langkah per baris. Arah kiri dibuat dengan mencerminkan gambar samping.

- Setelah mengubah cerita atau permainan kecil, jalankan kedua gaya `--otomatis` dan sekali dengan `--pulang`. Semuanya harus mencetak `TAMAT` dan keluar dengan kode 0.
- Suara ada di `assets/suara`; asal tiap berkas dicatat di `SUMBER.md` di sana. Azan, bacaan Al-Qur'an, dan doa tidak boleh dibuat AI. Baca ADR-0004.
- Setiap kegiatan memasang lokasi dan pakaiannya sendiri, dan menaruh akibat pilihan di `Keadaan.tanda`, karena game disimpan di awal kegiatan. Baca ADR-0005.
- Judul dan nama memakai Baloo 2, teks memakai Nunito. Jangan pakai huruf piksel: pemilik proyek menilainya kurang jelas.
- Urutan kegiatan seminggu ada di `skrip/minggu.gd`. Isinya di `skrip/rutin.gd` (berulang tiap hari), `skrip/kejadian.gd` (sekali seminggu), dan `skrip/jumat.gd` (hari libur); dunia di `skrip/utama.gd`; tampilan di `skrip/antarmuka.gd`.

## Aturan isi

- Santri makan di dapur. Makanan hanya boleh dibawa ke asrama untuk santri yang sakit.
- TV hanya ada satu, di teras pondok. Jangan menaruh TV di kamar.
- Nama stasiun radio, film, dan acara nyata tidak dipakai. Cerita di radio dikarang sendiri.
- Rokok tidak boleh muncul dalam gambar maupun teks. Baca ADR-0003.
- Ayat, hadis, dan doa tidak pernah diketik ulang atau dibuat AI, dan harus diperiksa ustadz sebelum rilis.
- Ibadah tidak diberi angka pahala atau tingkat iman.
- Repo ini publik: jangan menulis nama asli pondok, orang, atau cerita pribadi.

## Aturan kerja

- Ketika mengambil keputusan arsitektur atau teknologi, tulis ADR di `docs/adr/` sebelum implementasi.
- Jangan edit ADR lama. Kalau digantikan, buat ADR baru dan ubah status yang lama jadi `Superseded by ADR-XXXX`.
- Kalau alur permainan berubah, perbarui `docs/domain/business-flow.md` di PR yang sama.
