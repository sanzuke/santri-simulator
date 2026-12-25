# ADR-0004: Membuat musik dan suara lingkungan dengan ElevenLabs

- **Status:** Accepted
- **Tanggal:** 2026-12-26
- **Pengambil keputusan:** pemilik proyek

## Context

Prototipe belum bersuara. Pemilik proyek sudah berlangganan ElevenLabs paket Starter dan mengizinkan sekitar 1.000 kredit untuk contoh pertama. Game ini gratis dan dibuat perorangan.

## Options considered

1. **ElevenLabs** — nuansanya bisa dipesan, memakai kredit yang sudah ada. Syaratnya bergantung pada paket dan pendapatan.
2. **Pustaka bebas (CC0)** — syaratnya longgar, tetapi musik bernuansa Sunda jarang dan gayanya sulit seragam.

## Decision

Kita pilih ElevenLabs untuk musik dan suara lingkungan. Hasilnya disimpan sebagai OGG di `assets/suara`, sehingga game tetap berjalan tanpa internet.

Azan, bacaan Al-Qur'an, dan doa tidak termasuk. Semuanya hanya boleh berasal dari rekaman asli yang berizin. Musik juga tidak diputar di masjid.

## Consequences

**Yang jadi lebih mudah:**
- Suara baru bisa dibuat tanpa pemusik.

**Yang jadi lebih sulit / harga yang kita bayar:**
- Ketentuan musiknya hanya mengizinkan "Indie Games" (pendapatan game di bawah US$500.000 dan pengembang di bawah US$1 juta setahun), bukan "Studio Games".
- Paket Starter hanya untuk perorangan dan tidak mengizinkan musiknya dirilis di layanan streaming.
- Berkas suara tidak otomatis ikut lisensi kode. Ini perlu disebut saat lisensi repo ditentukan.

**Yang perlu dipantau:**
- Baca ulang ketentuannya sebelum rilis di Google Play, atau kalau proyek berpindah ke badan usaha.

## References

- Ketentuan musik: https://elevenlabs.io/music-terms (dibaca 2026-12-25)
- Asal tiap berkas: `assets/suara/SUMBER.md`
