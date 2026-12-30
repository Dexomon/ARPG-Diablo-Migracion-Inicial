"""Empaquetado local de una exportación Windows. No sube ni ejecuta archivos."""
import hashlib
import json
import re
import sys
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED


def package(exe, project):
    manifest = json.loads((project / "INSTALL_MANIFEST.json").read_text(encoding="utf-8"))
    version = manifest["gameplayRelease"]
    if not re.fullmatch(r"GODOT-[0-9]+A\.[0-9]+", version):
        raise ValueError("Versión inesperada en play/godot.")
    link = (project / "scripts/coop/link.gd").read_text(encoding="utf-8")
    if f'const BUILD := "{version}"' not in link.splitlines():
        raise ValueError("La versión de red y el manifiesto no coinciden.")
    if exe.name.lower() != "edran.exe" or not exe.is_file():
        raise ValueError("Exportá el juego como Edran.exe en una carpeta vacía.")
    with exe.open("rb") as stream:
        if stream.read(2) != b"MZ":
            raise ValueError("El archivo no es un ejecutable de Windows.")
        stream.seek(-4, 2)
        embedded = stream.read(4) == b"GDPC"
    pck = exe.with_suffix(".pck")
    if pck.is_file() == embedded:
        raise ValueError("Falta el .pck o hay dos paquetes. Exportá en otra carpeta vacía.")
    files = [exe]
    if not embedded:
        with pck.open("rb") as stream:
            if stream.read(4) != b"GDPC":
                raise ValueError("El PCK no es válido.")
        files.append(pck)
    # El preset GL de Edran no necesita un SDK ni el ejecutable de consola.
    for name in ("libEGL.dll", "libGLESv2.dll", "D3D12Core.dll", "d3d12SDKLayers.dll", "WinPixEventRuntime.dll"):
        lib = exe.parent / name
        if lib.is_file():
            files.append(lib)
    folder = "Edran-" + version
    out = exe.parent / (folder + "-Windows.zip")
    start = f'@echo off\r\nsetlocal\r\ncd /d "%~dp0{folder}" || exit /b 1\r\nstart "" ".\\Edran.exe"\r\n'
    with out.open("xb") as dest:
        try:
            with ZipFile(dest, "w", ZIP_DEFLATED, compresslevel=4) as z:
                for file in files:
                    z.write(file, folder + "/" + file.name)
                z.writestr(folder + "/VERSION.txt", version + "\r\n" + manifest["gameplayCommit"] + "\r\n")
                z.writestr("Jugar-Edran.cmd", start)
            dest.close()
            with ZipFile(out) as z:
                if z.testzip() is not None:
                    raise ValueError("El ZIP generado está dañado.")
        except BaseException:
            dest.close()
            out.unlink()
            raise
    digest = hashlib.sha256()
    with out.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
    return out, digest.hexdigest()


if __name__ == "__main__":
    try:
        if len(sys.argv) != 2:
            raise ValueError("Arrastrá Edran.exe sobre Empaquetar-Edran.cmd.")
        path, checksum = package(Path(sys.argv[1]).resolve(), Path(__file__).resolve().parents[2])
        print("Paquete verificado", path, "\nSHA-256", checksum)
        print("Compartí el ZIP por un canal privado. No se publicó nada.")
    except (ValueError, KeyError, OSError) as error:
        sys.exit(str(error))
