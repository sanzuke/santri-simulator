# Alur Permainan — Santri Simulator

> Dokumen *living*: selalu mencerminkan kondisi sekarang. Edit di tempat, jangan
> bikin versi baru. Riwayatnya ada di `git log -p docs/domain/business-flow.md`.

**Terakhir diverifikasi:** 2026-12-25, dengan prototipe satu hari

## Ringkasan

Pemain menjalani hari-hari santri dari lulus SD sampai kuliah. Versi pertama hanya caturwulan pertama Tsanawiyyah: 14 hari main, masing-masing sekitar 6 menit.

## Alur satu hari

| Waktu | Kegiatan |
|---|---|
| Sebelum Subuh | Bangun, antre kamar mandi |
| Subuh | Shalat berjamaah, lalu mengaji |
| 06.00–06.30 | Sarapan |
| 07.00–12.00 | Sekolah, istirahat 09.00–10.00, ditutup Zuhur berjamaah |
| 13.00–16.00 | Makan siang, bebas |
| 16.00 | Asar berjamaah, bebas, antre kamar mandi |
| 17.00 | Makan sore |
| Magrib–Isya | Shalat berjamaah, belajar atau membaca Al-Qur'an |
| Setelah Isya | Bebas, umumnya tidur sekitar 21.00 |

**Irama mingguan:** boleh pulang Kamis sore; Jumat pagi bersih-bersih kamar; Jumat siang bebas sampai 17.00; Sabtu pagi Baiat di lapangan.

## Ukuran pemain

Tenaga, hati, ilmu, kepercayaan, dan uang saku.

## Antre kamar mandi

Permainan kecil yang muncul dua kali sehari, pagi dan sore. Waktu antre memotong waktu kegiatan berikutnya.

- **Ada yang menyalip:** pemain bisa menegur, membiarkan, atau ikut menyalip. Ikut menyalip lebih cepat, tetapi menurunkan kepercayaan teman.
- **Ada yang meminta sampo atau pasta gigi:** pemain bisa berbagi atau menolak. Berbagi menghabiskan persediaan, yang harus dibeli lagi dengan uang saku. Teman yang pernah dibantu akan membalas saat persediaan pemain habis.

## Kejadian mie instan di lemari

1. Seorang teman dimintai mie instan dan mengaku tidak punya, padahal di lemarinya ada banyak.
2. Teman-teman mengetahuinya, lalu lemarinya dibobol. Pemain bisa ikut, menolak, atau memperingatkannya.
3. Teman itu menangis. Ia tidak sakit hati, tetapi menjadikannya teguran untuk mulai berbagi.
4. Kejadian ditutup dengan makan mie bersama.

Melapor kepada ustadz atau ketua ruangan tetap bisa dipilih, tetapi teman sekamar menganggapnya tidak lumrah. Masalah biasanya selesai di antara mereka sendiri karena kebersamaan.

## Prototipe satu hari

Satu hari Jumat, sekitar 5 menit, untuk menguji apakah iramanya menyenangkan.

1. Bangun: langsung atau menunda. Menunda memajukan jam 9 menit.
2. Antre kamar mandi. Setiap orang di depan memakan 6 menit. Selesai lewat 04.40 berarti terlambat Subuh.
3. Subuh berjamaah. Yang terlambat push-up 20 kali, lalu semua belajar tiga kosakata Arab.
4. Sarapan bertiga, lalu bersih-bersih kamar.
5. Ke kota atau menonton TV. Keduanya berujung di gerbang lewat 17.00: terlambat sendiri, atau menjemput teman yang terlambat.
6. Menyelinap dari sorot senter ustadz. Ketahuan berarti push-up bersama.
7. Malam: teman yang rindu rumah, lalu catatan hari itu.

## Kejadian versi pertama

1. Diantar orang tua ke pondok
2. Malam pertama dan suara dari sawah
3. Dua minggu pertama: rindu rumah
4. Kesiangan Subuh berjamaah
5. Baiat pertama
6. Makan sepiring bertiga
7. Jumat bersih-bersih dan menonton TV
8. Ke kota dan hampir terlambat kembali
9. Kucing-kucingan saat sidak
10. Kiriman uang berkurang saat krisis moneter
11. Mie instan di lemari: teman yang mengaku tidak punya, lemarinya dibobol
12. Tutup panci menjadi piring untuk berlima
13. Bercerita kepada ustadz pembimbing asrama
14. Ujian dan pulang liburan

**Aturan yang tidak terbaca dari kode:**
- Gagal tidak pernah menamatkan permainan, tetapi membuka cerita yang berbeda.
- Sifat awal santri menentukan seberapa cepat hati turun selama dua minggu pertama. Menangis tidak dianggap kelemahan.
- Pemain yang selalu menolak berbagi mulai dianggap pelit. Akibatnya bisa berlanjut ke kejadian lemari.
- Kejadian lemari memperlihatkan akibat, bukan cara membobolnya.

## Alur yang sengaja TIDAK didukung

- Angka pahala atau tingkat iman — ibadah bukan skor.
- Rokok — lihat ADR-0003.
- Hantu yang mengagetkan — rating naik ke 18+.
- Iklan dan pembelian di dalam game — game ini gratis tanpa mencari keuntungan.
