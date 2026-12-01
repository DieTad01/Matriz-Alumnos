# PyInstaller recipe for a portable Windows folder distribution.
from pathlib import Path
from PyInstaller.utils.hooks import collect_all

root = Path(SPECPATH)
webview_datas, webview_binaries, webview_hiddenimports = collect_all("webview")
datas = [
    (str(root / folder), folder)
    for folder in ("css", "js", "html", "resources")
]
datas.append((str(root / "index.html"), "."))
datas.append((str(root / "python" / "plantillas" / "matriz_sistemas.xlsx"), "python/plantillas"))
datas += webview_datas

a = Analysis(
    [str(root / "lanzar_app.py")],
    pathex=[str(root / "python")],
    binaries=webview_binaries,
    datas=datas,
    hiddenimports=["main", "algoritmo", "database", "importar", "laya", "cargar_datos", "exportar"] + webview_hiddenimports,
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
)
pyz = PYZ(a.pure)
exe = EXE(pyz, a.scripts, [], exclude_binaries=True, name="MatrizTriangular", console=False)
coll = COLLECT(exe, a.binaries, a.datas, name="MatrizTriangular")
