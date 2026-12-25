# Runbook Rilis

> Dokumen living. Langkah rilis Android ditulis saat ekspor Android disiapkan.

## Versi coba di peramban dan Windows

Perlu templat ekspor Godot 4.8 (Editor > Manage Export Templates).

```bash
mkdir -p bangun/web bangun/windows && touch bangun/.gdignore
godot --headless --path . --export-release Web bangun/web/index.html
godot --headless --path . --export-release Windows bangun/windows/santri-simulator.exe
python3 tools/siapkan_halaman.py   # hanya untuk halaman claude.ai, hasilnya di bangun/halaman
```

## Prasyarat Google Play

- Akun pribadi yang dibuat setelah 13 November 2023 wajib uji tertutup dengan minimal 12 penguji selama 14 hari berturut-turut sebelum mengajukan rilis ([syarat](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)).
- Materi agama sudah diperiksa ustadz.
- Kunci penandatanganan disimpan di luar repo.
