# ADR-0001: Pakai Godot 4.8 dan rilis ke Android lebih dulu

- **Status:** Accepted
- **Tanggal:** 2026-12-25
- **Pengambil keputusan:** Sanzuke

## Context

Game dikerjakan satu programmer, gratis, dan ditujukan untuk calon santri, alumni, serta umum. Game butuh teks Arab dan harus bisa dimainkan tanpa internet.

## Options considered

1. **Godot 4.8** — gratis tanpa royalti, ringan untuk 2D, mesin teksnya merangkai huruf Arab.
2. **Unity** — ekosistem lebih besar, tetapi hanya unggul kalau programmer sudah menguasainya.

## Decision

Kita pilih Godot 4.8 dengan target Android, karena paling ringan biayanya untuk game 2D satu orang. Versi Windows dipakai untuk uji coba.

## Consequences

**Yang jadi lebih mudah:**
- Tidak ada biaya lisensi untuk game gratis.
- Satu proyek menghasilkan versi Android dan Windows.

**Yang jadi lebih sulit / harga yang kita bayar:**
- Paket aset dan layanan pihak ketiga lebih sedikit daripada Unity.

**Yang perlu dipantau:**
- Tampilan harakat Arab di ponsel. Ini belum diuji, dan keputusan perlu ditinjau kalau hasilnya buruk.
