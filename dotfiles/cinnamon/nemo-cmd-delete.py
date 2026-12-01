#!/usr/bin/env python3
# ⌘⌫ en Nemo: mueve a la papelera.
#
# La tecla física ⌘ emite Control_L (opción ctrl:swap_lwin_lctl), así que al
# pulsar ⌘+⌫ llega Ctrl+BackSpace. Nemo solo tiene "Mover a la papelera"
# atado a Supr mediante un GtkBindingSet interno; su archivo accels/nemo no
# puede añadir esa combinación. Este daemon captura Ctrl+BackSpace SOLO
# mientras Nemo tiene el foco y envía Supr. Al cambiar a otra aplicación
# libera la combinación, de modo que allí Ctrl+⌫ sigue borrando palabras.
import fcntl
import os
import sys
import time

from Xlib import X, XK, display
from Xlib.ext import xtest

LOCK = os.path.expanduser("~/.cache/nemo-cmd-delete.lock")


def main():
    os.makedirs(os.path.dirname(LOCK), exist_ok=True)
    lock = open(LOCK, "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        return 0  # ya hay una instancia

    # Al iniciar sesión, DISPLAY puede tardar un instante en estar listo.
    d = None
    for _ in range(50):
        try:
            d = display.Display()
            break
        except Exception:
            time.sleep(0.2)
    if d is None:
        print("No se pudo abrir el display X", file=sys.stderr)
        return 1

    root = d.screen().root
    backspace = d.keysym_to_keycode(XK.string_to_keysym("BackSpace"))
    delete = d.keysym_to_keycode(XK.string_to_keysym("Delete"))
    if not backspace or not delete:
        print("No se pudieron resolver las teclas BackSpace/Delete", file=sys.stderr)
        return 1

    root.change_attributes(event_mask=X.FocusChangeMask)
    state = {"grabbed": False}

    def active_window():
        try:
            focus = d.get_input_focus().focus
        except Exception:
            return None
        if focus in (X.NONE, X.PointerRoot):
            return None
        return focus

    def is_nemo(win):
        try:
            while win is not None and win != root:
                try:
                    wm_class = win.get_wm_class()
                except Exception:
                    wm_class = None
                if wm_class:
                    return any("nemo" in str(c).lower() for c in wm_class)
                try:
                    win = win.query_tree().parent
                except Exception:
                    return False
        except Exception:
            return False
        return False

    def set_grab(active):
        try:
            if active and not state["grabbed"]:
                root.grab_key(backspace, X.ControlMask, False,
                              X.GrabModeAsync, X.GrabModeAsync)
                root.grab_key(delete, X.ControlMask, False,
                              X.GrabModeAsync, X.GrabModeAsync)
                state["grabbed"] = True
                d.sync()
            elif not active and state["grabbed"]:
                root.ungrab_key(backspace, X.ControlMask)
                root.ungrab_key(delete, X.ControlMask)
                state["grabbed"] = False
                d.sync()
        except Exception as exc:
            print(f"aviso: no se pudo ajustar el grab: {exc}", file=sys.stderr)
            state["grabbed"] = False

    set_grab(is_nemo(active_window()))

    while True:
        try:
            while d.pending_events():
                event = d.next_event()
                if event.type in (X.FocusIn, X.FocusOut):
                    set_grab(is_nemo(active_window()))
                elif event.type == X.KeyPress and state["grabbed"]:
                    xtest.fake_input(d, X.KeyPress, delete)
                    xtest.fake_input(d, X.KeyRelease, delete)
                    d.sync()
            time.sleep(0.05)
            set_grab(is_nemo(active_window()))
        except KeyboardInterrupt:
            return 0
        except Exception as exc:
            print(f"aviso: {exc}", file=sys.stderr)
            state["grabbed"] = False
            time.sleep(0.2)


if __name__ == "__main__":
    sys.exit(main())
