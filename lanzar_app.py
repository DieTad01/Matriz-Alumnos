"""Inicia el servidor local dentro de una ventana de escritorio."""

import ctypes
import socket
import threading
import time

import uvicorn
import webview
from main import app


def puerto_disponible() -> int:
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


def main() -> None:
    puerto = puerto_disponible()
    servidor = uvicorn.Server(
        uvicorn.Config(app, host="127.0.0.1", port=puerto, log_level="warning")
    )
    hilo = threading.Thread(target=servidor.run, daemon=True)
    hilo.start()

    try:
        for _ in range(600):
            if servidor.started:
                break
            if not hilo.is_alive():
                raise RuntimeError("No se pudo iniciar el servidor local.")
            time.sleep(0.1)
        else:
            raise RuntimeError("El servidor local tardó demasiado en iniciar.")

        webview.create_window(
            "Matriz Triangular",
            f"http://127.0.0.1:{puerto}/html/panel.html",
            width=1200,
            height=800,
            min_size=(900, 600),
        )
        # PyWebView bloquea descargas por defecto; habilita su diálogo Guardar como.
        webview.settings["ALLOW_DOWNLOADS"] = True
        webview.start()
    finally:
        servidor.should_exit = True
        hilo.join(timeout=5)


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        ctypes.windll.user32.MessageBoxW(
            None,
            f"No se pudo iniciar Matriz Triangular.\n\n{error}",
            "Matriz Triangular",
            0x10,
        )
