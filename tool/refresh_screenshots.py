"""Hasilkan screenshot Play Store dari golden test terbaru.

Golden test sudah diverifikasi terhadap UI saat ini, jadi ini menggantikan
screenshot lama yang masih menampilkan fitur yang sudah dihapus.

Cara pakai: python tool/refresh_screenshots.py
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
GOLDEN = ROOT / "test" / "golden"
STORE = ROOT / "store"

PETA = [
    ("semu_fitur.png", "screenshot_01_semua_fitur.png", (1152, 2496)),
    ("panduan_bacaan.png", "screenshot_02_panduan.png", (1152, 2496)),
    ("panduan_atas.png", "screenshot_03_panduan_atas.png", (1152, 2496)),
    ("beranda_lengkap.png", "screenshot_04_beranda.png", (1152, 2496)),
    ("kartu_akun_masuk.png", "screenshot_05_kartu.png", (1152, 2048)),
    ("backup_atas.png", "screenshot_06_cadangan.png", (1152, 2496)),
]


def main():
    for sumber, tujuan, ukuran in PETA:
        with Image.open(GOLDEN / sumber) as img:
            hasil = img.convert("RGB").resize(ukuran, Image.Resampling.LANCZOS)
            hasil.save(STORE / tujuan, "PNG", optimize=True)
        print(f"{tujuan}: {ukuran[0]}x{ukuran[1]}")


if __name__ == "__main__":
    main()
