"""Inicia la aplicación local y abre el panel en el navegador predeterminado."""

import socket
import threading
import time
import webbrowser

import uvicorn
from main import app


def puerto_disponible() -> int:
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


def main() -> None:
    puerto = puerto_disponible()
    servidor = uvicorn.Server(
        uvicorn.Config(app, host="127.0.0.1", port=puerto, log_level="info")
    )
    hilo = threading.Thread(target=servidor.run, daemon=True)
    hilo.start()

    url = f"http://127.0.0.1:{puerto}/html/panel.html"
    for _ in range(600):
        if servidor.started:
            webbrowser.open(url)
            break
        if not hilo.is_alive():
            raise RuntimeError("No se pudo iniciar el servidor local.")
        time.sleep(0.1)
    else:
        raise RuntimeError("El servidor local tardó demasiado en iniciar.")

    try:
        while hilo.is_alive():
            hilo.join(timeout=1)
    except KeyboardInterrupt:
        servidor.should_exit = True


if __name__ == "__main__":
    main()
