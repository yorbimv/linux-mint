# Efectos de ventana en Cinnamon/Muffin

Todo lo visible en este equipo se consigue con **extensiones de Cinnamon** sobre Muffin. No hay Compiz, CCSM, Plank ni panel Xfce: la sesión es únicamente Cinnamon.

## Estado actual

| Evento | Ajuste | Efecto(s) |
| --- | --- | --- |
| Abrir ventana o diálogo | Fijo `0` | Apparition |
| Cerrar ventana | Aleatorio `999` | Apparition (`0`), Morph (`29`), Wisps (`20`) |
| Minimizar | Aleatorio `999` | Solo Magic Lamp (`26`) |
| Restaurar | Aleatorio `999` | Solo Magic Lamp (`26`) |
| Elevar ventana | `1000` | Sin efecto |
| Ciclo de escritorios | `workspace-cycle=true` | Envolve en ambos sentidos |

`Team Rocket (23)` quedó fuera de la rotación de cierre a petición; sigue instalado y disponible.

## Extensiones activas

| Extensión | Origen | Para qué sirve |
| --- | --- | --- |
| `Desktop-Cube-Reloaded@klangman` | [github](https://github.com/klangman/Desktop-Cube-Reloaded) | Cubo 3D de escritorios |
| `compiz-windows-effect@hermes83.github.com` | [cinnamon-spices](https://github.com/linuxmint/cinnamon-spices-extensions) | Ventanas gelatinosas (*wobble*) |
| `CinnamonMagicLamp@klangman` | [github](https://github.com/klangman/CinnamonMagicLamp) | Lámpara mágica al minimizar/restaurar |
| `CinnamonBurnMyWindows@klangman` | [github](https://github.com/klangman/CinnamonBurnMyWindows) | Efectos de abrir/cerrar/minimizar |
| `mouse-click-effects@anaximeno` | [github](https://github.com/anaximeno/mouse-click-effects) | Efectos visuales al hacer clic |

> La extensión `CinnamonMagicLamp` y el efecto `Magic Lamp` de Burn My Windows intervienen los dos al minimizar. Si notas el efecto duplicado, desactiva uno de los dos; la configuración actual los conserva.

## Catálogo de Burn My Windows

Hay 28 efectos. Los marcados como **en uso** participan en los eventos de la tabla anterior; el resto está disponible pero sin asignar.

| ID | Efecto | Estado |
| ---: | --- | --- |
| `0` | Apparition | En uso: abrir y rotación de cierre |
| `2` | Doom | Disponible |
| `3` | Energize A | Disponible |
| `4` | Energize B | Disponible |
| `5` | Fire | Disponible |
| `6` | Glide | Disponible |
| `7` | Glitch | Disponible |
| `8` | Hexagon | Disponible |
| `9` | Incinerate | Disponible |
| `12` | Pixelate | Disponible |
| `13` | Pixel Wheel | Disponible |
| `14` | Pixel Wipe | Disponible |
| `15` | Portal | Disponible |
| `18` | TV Effect | Disponible |
| `19` | TV Glitch | Disponible |
| `20` | Wisps | En uso: rotación de cierre |
| `21` | Focus | Disponible |
| `22` | Aura Glow | Disponible |
| `23` | Team Rocket | Disponible (desmarcado) |
| `24` | RGB Warp | Disponible |
| `25` | Mushroom | Disponible |
| `26` | Magic Lamp | En uso: minimizar y restaurar |
| `27` | Aperture Panels | Disponible |
| `28` | Wormhole | Disponible |
| `29` | Morph | En uso: rotación de cierre |
| `30` | Materialize | Disponible |
| `31` | Shredder | Disponible |
| `32` | Venetian Blinds | Disponible |

Valores especiales: `Randomized = 999`, `None = 1000`.

La configuración completa está en [`dotfiles/cinnamon/burn-my-windows.json`](../dotfiles/cinnamon/burn-my-windows.json) y se copia tal cual a:

```
~/.config/cinnamon/spices/CinnamonBurnMyWindows@klangman/CinnamonBurnMyWindows@klangman.json
```

## Probar un efecto

1. Abre la configuración: `xlet-settings extension CinnamonBurnMyWindows@klangman`.
2. Entra en **Effect Settings** y elige el efecto.
3. Pulsa **Open effect preview window**.
4. Cierra la ventana de vista previa con su botón **Close** para ver la animación.

Para recargar la extensión tras cambiar el JSON usa el menú ⚙️ → **Recargar CinnamonBurnMyWindows@klangman**. No recargues mediante D-Bus: en este equipo provocó un bloqueo de Cinnamon.

## Reaplicar desde el repo

```bash
./install.sh 13
```

Ese paso instala las extensiones desde sus repositorios, parchea `metadata.json` para aceptar Cinnamon 6.6, activa las cinco extensiones, fija `workspace-cycle=true` y copia la configuración de Burn My Windows.
