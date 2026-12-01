# PyInstaller recipe for a portable Windows folder distribution.
from pathlib import Path

root = Path(SPECPATH)
datas = [
    (str(root / folder), folder)
    for folder in ("css", "js", "html", "resources")
]
datas.append((str(root / "index.html"), "."))
datas.append((str(root / "python" / "plantillas" / "matriz_sistemas.xlsx"), "python/plantillas"))

a = Analysis(
    [str(root / "lanzar_app.py")],
    pathex=[str(root / "python")],
    binaries=[],
    datas=datas,
    hiddenimports=["main", "algoritmo", "database", "importar", "laya", "cargar_datos", "exportar"],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
)
pyz = PYZ(a.pure)
exe = EXE(pyz, a.scripts, [], exclude_binaries=True, name="MatrizTriangular", console=True)
coll = COLLECT(exe, a.binaries, a.datas, name="MatrizTriangular")
