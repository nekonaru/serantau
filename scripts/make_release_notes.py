#!/usr/bin/env python3
"""Build a GitHub Release body from CHANGELOG.md and CHANGELOG.id.md."""

import re
import sys
from pathlib import Path


def section_for_version(text: str, version: str) -> str:
    pattern = re.compile(
        r"^## v" + re.escape(version) + r"\s*\n(.*?)(?=^## v|\Z)",
        re.MULTILINE | re.DOTALL,
    )
    match = pattern.search(text)
    if not match:
        raise SystemExit(f"Version v{version} not found in changelog.")
    return match.group(1).strip()


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: make_release_notes.py X.Y.Z", file=sys.stderr)
        return 2
    version = sys.argv[1].removeprefix("v")
    en_text = Path("CHANGELOG.md").read_text(encoding="utf-8")
    id_text = Path("CHANGELOG.id.md").read_text(encoding="utf-8")
    en = section_for_version(en_text, version)
    id_section = section_for_version(id_text, version)
    body = f"""# English

{en}

## Install / Update

Download the file for your platform from Assets below, open it and follow the prompts. Requires Android 7.0 (API 24) or Windows 10 (64-bit). Use `serantau-android-arm64-v8a.apk` on most modern Android phones, `serantau-android-armeabi-v7a.apk` on older 32-bit phones, and `serantau-windows.exe` on Windows.

<br>

---

<br>

# Bahasa Indonesia

{id_section}

## Instalasi / Update

Download file untuk platformmu dari Assets di bawah, buka, lalu ikuti petunjuknya. Membutuhkan Android 7.0 (API 24) atau Windows 10 (64-bit). Gunakan `serantau-android-arm64-v8a.apk` di sebagian besar HP Android modern, `serantau-android-armeabi-v7a.apk` di HP 32-bit yang lebih lama, dan `serantau-windows.exe` di Windows.
"""
    Path("release-notes.md").write_text(body, encoding="utf-8")
    print(f"Wrote release-notes.md for v{version}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
