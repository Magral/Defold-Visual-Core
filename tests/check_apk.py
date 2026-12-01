import struct
import sys
from pathlib import Path
from zipfile import ZipFile

(root,) = sys.argv[1:]
(apk,) = Path(root).rglob("*.apk")
with ZipFile(apk) as archive:
    assert archive.testzip() is None, "corrupt APK"
    libraries = [name for name in archive.namelist() if name.startswith("lib/") and name.endswith(".so")]
    abis = {name.split("/")[1] for name in libraries}
    assert abis == {"arm64-v8a"}, abis
    assert "AndroidManifest.xml" in archive.namelist()
    for library in libraries:
        with archive.open(library) as image:
            header = image.read(20)
        assert header[:6] == b"\x7fELF\x02\x01", library
        assert struct.unpack_from("<H", header, 18)[0] == 183, library
print(f"Verified {apk.name}: {len(libraries)} AArch64 shared libraries")
