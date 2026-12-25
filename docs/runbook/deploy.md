# Runbook Rilis

> Dokumen living.

## Versi coba di peramban dan Windows

Perlu templat ekspor Godot 4.8 (Editor > Manage Export Templates).

```bash
mkdir -p bangun/web bangun/windows && touch bangun/.gdignore
godot --headless --path . --export-release Web bangun/web/index.html
godot --headless --path . --export-release Windows bangun/windows/santri-simulator.exe
python3 tools/siapkan_halaman.py   # hanya untuk halaman claude.ai, hasilnya di bangun/halaman
```

## APK uji untuk ponsel

Perlu JDK dan Android SDK (build-tools 36.1.0, platform 36, cmdline-tools). Isi letaknya di Editor Settings > Export > Android. Preset ini memakai templat siap pakai, jadi hanya `apksigner` yang benar-benar dijalankan.

```bash
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=/jalur/ke/kunci.keystore
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=uji
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=...
mkdir -p bangun/android
godot --headless --path . --export-release Android bangun/android/santri-simulator.apk
apksigner verify -v bangun/android/santri-simulator.apk
```

- Naikkan `version/code` di `export_presets.cfg` untuk setiap APK yang dibagikan.
- Semua APK uji harus memakai kunci yang sama. Kalau kuncinya berbeda, penguji harus menghapus game dulu sebelum memasang yang baru.
- Kunci uji tidak dipakai untuk Google Play. Buat kunci rilis tersendiri dan simpan cadangannya.
- Nama paket `io.github.sanzuke.santrisimulator` tidak bisa diganti setelah terbit di Google Play. Google Play meminta format AAB, yang belum disiapkan.

## Prasyarat Google Play

- Akun pribadi yang dibuat setelah 13 November 2023 wajib uji tertutup dengan minimal 12 penguji selama 14 hari berturut-turut sebelum mengajukan rilis ([syarat](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)).
- Materi agama sudah diperiksa ustadz.
- Kunci penandatanganan disimpan di luar repo.
