# ADR-0002: Pixel art tampak atas dengan tokoh yang berjalan bebas

- **Status:** Accepted
- **Tanggal:** 2026-12-25
- **Pengambil keputusan:** Sanzuke

## Context

Tidak ada anggota tim yang bisa menggambar. AI gambar cukup andal untuk gambar diam, tetapi sulit menjaga bentuk tokoh yang sama di banyak gambar langkah.

## Options considered

1. **Ilustrasi per lokasi** — sekitar 60 gambar diam, lebih mudah dibuat, tetapi pemain tidak bisa menjelajah.
2. **Pixel art, tokoh berjalan bebas** — lebih terasa hidup di pondok, tetapi butuh animasi.

## Decision

Kita pilih pixel art dengan tokoh berjalan bebas. Gambar dibuat lewat kode di `tools/buat_gambar.py`, sehingga semua tokoh memakai kerangka gerak dan palet yang sama.

## Consequences

**Yang jadi lebih mudah:**
- Tokoh baru cukup ditambah dengan warna dan perlengkapan yang berbeda.
- Tidak ada izin aset pihak ketiga yang harus diurus.

**Yang jadi lebih sulit / harga yang kita bayar:**
- Benda baru harus digambar lewat kode, lebih lambat daripada memakai paket aset.

**Yang perlu dipantau:**
- Kalau membuat lokasi terlalu lama, pertimbangkan paket aset jadi untuk lantai, pohon, dan bangunan.
