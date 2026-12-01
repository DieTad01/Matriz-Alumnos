$ErrorActionPreference = "Stop"

$Project = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Project

if (-not (Test-Path ".venv\Scripts\python.exe")) {
    py -3 -m venv .venv
}

$Python = Join-Path $Project ".venv\Scripts\python.exe"
& $Python -m pip install --upgrade pip
& $Python -m pip install -r requeriments.txt pyinstaller
& $Python -m PyInstaller --noconfirm --clean MatrizTriangular.spec

Write-Host "Aplicación lista en: $Project\dist\MatrizTriangular"
Write-Host "Comparte esa carpeta comprimida como ZIP."
