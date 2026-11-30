#!/usr/bin/env python3
"""Estado de los remotes rclone con --rc; imprime: nombre<TAB>estado.

Lo llama el applet cada 2 segundos. Solo consulta
http://127.0.0.1:<puerto>/core/stats. Guarda el último totalBytes visto en
~/.cache/cloud-sync-status.json para distinguir "sincronizando" de
"Ya terminó": rclone mantiene `transfers` y `bytes` tras la transferencia,
así que se considera activo durante 5 segundos después del último cambio.
"""

import json
import time
import urllib.request
from pathlib import Path

REMOTES = [
    ("Google Drive", 5572),
    ("Google Drive 2", 5573),
    ("Google Drive 3", 5574),
    ("OneDrive", 5580),
]
ESTADO = Path.home() / ".cache/cloud-sync-status.json"
VENTANA = 5


def cargar_estado():
    try:
        return json.loads(ESTADO.read_text(encoding="utf-8"))
    except Exception:
        return {}


def estado_remoto(puerto, previo, ahora):
    peticion = urllib.request.Request(
        f"http://127.0.0.1:{puerto}/core/stats",
        data=b"{}",
        method="POST",
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(peticion, timeout=1.5) as respuesta:
        datos = json.load(respuesta)

    # totalBytes es acumulativo: detecta también transferencias pequeñas.
    bytes_actual = int(datos.get("totalBytes") or 0)
    velocidad = float(datos.get("speed") or 0)
    bytes_previos = int(previo.get("bytes", 0))
    ultimo = float(previo.get("ultimo", 0))

    if bytes_actual < bytes_previos:  # rclone se reinició
        bytes_previos, ultimo = 0, 0

    if bytes_actual > bytes_previos or velocidad > 0:
        bytes_previos = max(bytes_actual, bytes_previos)
        ultimo = ahora
    elif ahora - ultimo > VENTANA:
        ultimo = 0

    previo["bytes"] = bytes_previos
    previo["ultimo"] = ultimo
    activo = velocidad > 0 or (ahora - ultimo) < VENTANA
    return ("sync" if activo else "idle"), previo


estado = cargar_estado()
ahora = time.time()
lineas = []
for nombre, puerto in REMOTES:
    try:
        valor, estado[str(puerto)] = estado_remoto(
            puerto, estado.get(str(puerto), {}), ahora)
    except Exception:
        valor = "offline"
    lineas.append(f"{nombre}\t{valor}")

print("\n".join(lineas))
try:
    ESTADO.parent.mkdir(parents=True, exist_ok=True)
    ESTADO.write_text(json.dumps(estado), encoding="utf-8")
except Exception:
    pass
