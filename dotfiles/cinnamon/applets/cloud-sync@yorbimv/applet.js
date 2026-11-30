const Applet = imports.ui.applet;
const GLib = imports.gi.GLib;
const Mainloop = imports.mainloop;
const Util = imports.misc.util;

// Iconos del panel: nube en reposo y flechas de sincronización (Papirus).
const ICON_IDLE = "/usr/share/icons/Papirus/22x22/panel/cloudstatus.svg";
const ICON_SYNC = "/usr/share/icons/Papirus/22x22/panel/nutstore-synchronizing-panel.svg";

class CloudSyncApplet extends Applet.IconApplet {
    constructor(metadata, orientation, panel_height, instanceId) {
        super(orientation, panel_height, instanceId);

        this._helper = GLib.build_filenamev([
            GLib.get_home_dir(), ".local", "share", "cinnamon",
            "applets", "cloud-sync@yorbimv", "status.py"
        ]);
        this._icon = null;
        this._set_icon(ICON_IDLE);
        this.set_applet_tooltip(_("Nubes: comprobando..."));

        this._update();
        this._timeout = Mainloop.timeout_add(2000, () => {
            this._update();
            return true;
        });
    }

    _set_icon(ruta) {
        if (this._icon === ruta) return;
        this.set_applet_icon_path(ruta);
        this._icon = ruta;
    }

    _update() {
        let salida = "";
        try {
            const [ok, stdout] = GLib.spawn_command_line_sync(this._helper);
            if (ok && stdout) salida = new TextDecoder().decode(stdout);
        } catch (e) {
            salida = "";
        }

        const estados = salida.split("\n").filter(l => l.trim() !== "").map(l => {
            const partes = l.split("\t");
            return { nombre: partes[0] || "?", estado: partes[1] || "offline" };
        });
        const etiquetas = {
            sync: _("sincronizando"),
            idle: _("al día"),
            offline: _("sin conectar")
        };
        const activos = estados.filter(e => e.estado === "sync").map(e => e.nombre);

        this._set_icon(activos.length > 0 ? ICON_SYNC : ICON_IDLE);

        let tooltip = activos.length > 0
            ? _("Sincronizando: ") + activos.join(", ")
            : _("Nubes al día");
        tooltip += "\n" + estados.map(e =>
            `${e.nombre}: ${etiquetas[e.estado] || e.estado}`).join("\n");
        this.set_applet_tooltip(tooltip);
    }

    on_applet_clicked() {
        Util.spawnCommandLine(`nemo "${GLib.get_home_dir()}/.nube"`);
    }

    on_applet_removed_from_panel() {
        if (this._timeout) Mainloop.source_remove(this._timeout);
        this._timeout = null;
    }
}

function main(metadata, orientation, panel_height, instanceId) {
    return new CloudSyncApplet(metadata, orientation, panel_height, instanceId);
}
