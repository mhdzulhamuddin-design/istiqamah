"""Periksa semua library arm64 di APK agar kompatibel dengan halaman 16 KB.

Cara pakai:
    python tool/check_16kb.py [path-ke-apk]

Default: build/app/outputs/flutter-apk/app-debug.apk
"""
import struct
import sys
import zipfile

PAGE = 0x4000


def load_alignment(data: bytes):
    if data[:4] != b"\x7fELF" or data[4] != 2:
        return None
    e_phoff = struct.unpack_from("<Q", data, 32)[0]
    e_phentsize = struct.unpack_from("<H", data, 54)[0]
    e_phnum = struct.unpack_from("<H", data, 56)[0]
    aligns = []
    congruent = True
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        if struct.unpack_from("<I", data, off)[0] != 1:  # PT_LOAD
            continue
        p_offset = struct.unpack_from("<Q", data, off + 8)[0]
        p_vaddr = struct.unpack_from("<Q", data, off + 16)[0]
        p_align = struct.unpack_from("<Q", data, off + 48)[0]
        aligns.append(p_align)
        if p_offset % PAGE != p_vaddr % PAGE:
            congruent = False
    return aligns, congruent


def main():
    apk = sys.argv[1] if len(sys.argv) > 1 else (
        "build/app/outputs/flutter-apk/app-debug.apk"
    )
    gagal = []
    with zipfile.ZipFile(apk) as z:
        for name in z.namelist():
            if not (name.startswith("lib/arm64-v8a/") and name.endswith(".so")):
                continue
            hasil = load_alignment(z.read(name))
            if hasil is None:
                gagal.append((name, "bukan ELF64"))
                continue
            aligns, congruent = hasil
            ok = bool(aligns) and min(aligns) >= PAGE and congruent
            status = "OK" if ok else "PERLU PERBAIKAN"
            print(f"{name}: min_align={min(aligns):#x} congruent={congruent} -> {status}")
            if not ok:
                gagal.append((name, status))
    print(f"\n{len(gagal)} library bermasalah dari total arm64.")
    return 1 if gagal else 0


if __name__ == "__main__":
    raise SystemExit(main())
