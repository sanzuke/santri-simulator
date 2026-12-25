# ADR-0005: Menyimpan otomatis setiap awal kegiatan

- **Status:** Accepted
- **Tanggal:** 2026-12-26
- **Pengambil keputusan:** pemilik proyek (kebutuhan), Claude (caranya)

## Context

Satu minggu main kira-kira setengah jam, sedangkan game ponsel sering ditutup mendadak. Cerita ditulis sebagai urutan fungsi `await`, jadi posisi di tengah adegan tidak bisa disimpan begitu saja.

## Options considered

1. **Menyimpan di awal setiap kegiatan** — sederhana dan selalu konsisten. Pemain mengulang paling banyak satu kegiatan.
2. **Menyimpan posisi persis di tengah adegan** — tidak ada yang terulang, tetapi semua adegan harus ditulis ulang menjadi mesin keadaan.

## Decision

Kita pilih opsi 1. Satu minggu adalah daftar kegiatan di `skrip/minggu.gd`. Sebelum setiap kegiatan, isi autoload `Keadaan` ditulis ke `user://simpanan.json`. Berkas ditulis ke nama sementara dulu, baru diganti namanya, supaya simpanan lama tidak rusak kalau game mati saat menulis.

## Consequences

**Yang jadi lebih mudah:**
- Kegiatan baru cukup ditambahkan ke daftar.
- Pengujian bisa mulai dari hari mana pun.

**Yang jadi lebih sulit / harga yang kita bayar:**
- Setiap kegiatan harus memasang lokasi dan pakaiannya sendiri di awal.
- Semua yang memengaruhi kegiatan berikutnya harus disimpan di `Keadaan`, bukan di variabel cerita.
- Pilihan di tengah kegiatan terulang kalau game ditutup sebelum kegiatannya selesai.

**Yang perlu dipantau:**
- Kalau urutan atau isi simpanan berubah, naikkan `VERSI` di `skrip/keadaan.gd`. Simpanan dengan versi lain diabaikan. Setelah rilis, simpanan lama harus dipindahkan, bukan dibuang.

## References

- ADR terkait: ADR-0001
