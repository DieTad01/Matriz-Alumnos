# Matriz Triangular

Aplicación local para generar matrices académicas desde archivos `.sql`, `.sqlite3`, `.sqlite` o `.db`.

## Crear la versión portable para Windows

La compilación se realiza en una computadora Windows con Python instalado y conexión a internet para descargar las dependencias. Las personas que reciban la versión compilada no necesitan instalar Python ni conectarse a internet para generar matrices.

1. Abre PowerShell en la carpeta del proyecto.
2. Ejecuta:

   ```powershell
   .\crear_ejecutable_windows.ps1
   ```

3. Cuando termine, comprime la carpeta `dist\MatrizTriangular` como ZIP y comparte ese archivo.
4. En otra computadora Windows, la persona descomprime el ZIP y abre `MatrizTriangular.exe`.

La aplicación abre el panel en una ventana de escritorio, sin mostrar una terminal. Al cerrar esa ventana, también se detiene el servidor local. La ventana usa el runtime WebView2 de Microsoft Edge, que está disponible en la mayoría de las instalaciones actuales de Windows; si una computadora no lo tiene, hay que instalar el runtime de WebView2.

La base local se guarda en `%LOCALAPPDATA%\MatrizTriangular\data`, fuera de la carpeta de la aplicación, para que las actualizaciones no borren los datos.

## Ejecutar durante el desarrollo

```powershell
.\venv\Scripts\python.exe -m uvicorn main:app --app-dir python --port 8000
```

Abre `http://127.0.0.1:8000/html/panel.html`.
