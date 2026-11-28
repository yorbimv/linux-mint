#!/usr/bin/env python3
"""Abre el menú Whisker al tocar la tecla ⌘ del MacBook.

xcape convierte el toque suelto de ⌘ (Control_L) en la tecla Menu.
Este proceso escucha esa tecla y lanza xfce4-popup-whiskermenu.
"""
import subprocess
import sys

from Xlib import X, display

MENU_KEYSYM = 0xFF67  # XK_Menu


def main():
    d = display.Display()
    root = d.screen().root
    keycode = d.keysym_to_keycode(MENU_KEYSYM)
    root.grab_key(keycode, 0, False, X.GrabModeAsync, X.GrabModeAsync)
    d.sync()
    print(f"escuchando Menu (keycode {keycode})", flush=True)
    while True:
        event = d.next_event()
        if event.type == X.KeyPress and event.detail == keycode:
            print("⌘ tocado -> abriendo Whisker", flush=True)
            subprocess.Popen(
                ["xfce4-popup-whiskermenu"],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )


if __name__ == "__main__":
    main()
