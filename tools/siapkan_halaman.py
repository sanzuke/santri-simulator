"""Menyalin hasil ekspor web ke bangun/halaman dalam bentuk yang bisa dipasang sebagai halaman claude.ai.

Halaman claude.ai yang dibagikan lewat tautan publik tidak melayani berkas .pck,
jadi isinya dipindahkan ke paket.js.
"""
import base64
import shutil
from pathlib import Path

AKAR = Path(__file__).resolve().parent.parent / "bangun"
ASAL, TUJUAN = AKAR / "web", AKAR / "halaman"

TUJUAN.mkdir(exist_ok=True)
for berkas in ASAL.iterdir():
    if berkas.suffix not in (".pck", ".html") and berkas.name != "index.png":
        shutil.copy(berkas, TUJUAN)

isi = base64.b64encode((ASAL / "index.pck").read_bytes()).decode()
(TUJUAN / "paket.js").write_text(
    "{\nconst asli = window.fetch.bind(window);\n"
    f'const paket = Uint8Array.from(atob("{isi}"), c => c.charCodeAt(0));\n'
    "window.fetch = (alamat, opsi) => String(alamat).endsWith('index.pck')\n"
    "\t? Promise.resolve(new Response(paket)) : asli(alamat, opsi);\n}\n"
)
penanda = '<script src="index.js"></script>'
html = (ASAL / "index.html").read_text()
assert penanda in html, "kerangka.html berubah: penanda skrip tidak ditemukan"
(TUJUAN / "index.html").write_text(html.replace(penanda, '<script src="paket.js"></script>\n' + penanda))
