// allow -- what a device's owner has to switch on there, asked for here: a terminal, and files
// beyond one folder
//
// Both stay off until somebody at the device wants them, and nothing of this main machine can
// switch them on.  What it can do is say so where it is asked for, instead of greying the button
// out: which switch it is in the app there, and the line that does the same in a terminal there.

use alloc::string::String;

use bb_main::conf::PairedWorker;
use bb_main::fleet::WorkerView;
use ui::*;

use crate::id;
use crate::state::Gui;
use crate::tr::{t, tf};

#[derive(Clone, Copy, PartialEq)]
pub enum What {
    Terminal,
    /// every drive (WorkerStatus::files "all")
    Drives,
}

impl What {
    /// the line that allows it, typed on the device
    fn line(self) -> &'static str {
        match self {
            What::Terminal => "bb-worker config --terminal yes",
            What::Drives => "bb-worker config --files all",
        }
    }
}

pub struct Ask {
    what: What,
    name: String,
    linux: bool,
    /// asked for in the window of the device's files, not in the main one
    in_files: bool,
    open: Shared<i32>,
}

/// whether only its owner's word is missing: the device is there and new enough
pub fn missing(v: &WorkerView, what: What) -> bool {
    v.online
        && v.admitted
        && v.status.as_ref().is_some_and(|s| match what {
            What::Terminal => s.knows_terminal() && !s.terminal,
            What::Drives => s.knows_files() && s.files.is_empty(),
        })
}

impl Gui {
    pub fn ask_owner(&mut self, worker: &PairedWorker, what: What, in_files: bool) {
        self.allow = Some(Ask { what, name: worker.name.clone(), linux: worker.os == "linux", in_files, open: Shared::new(1) });
    }
}

/// The dialog that says it, in the window it was asked for in.
pub fn dialog(g: &mut Gui, ui: &mut Ui, in_files: bool) {
    let Some(a) = g.allow.as_ref().filter(|a| a.in_files == in_files) else { return };
    let (what, open) = (a.what, a.open.clone());
    let title = match what {
        What::Terminal => tf("Terminal auf „{}“ erlauben", &[&a.name]),
        What::Drives => tf("Alle Laufwerke von „{}“ freigeben", &[&a.name]),
    };
    if ui.dialog_begin(id::ALLOW, &title, &open) {
        let mut para = |style: u32, s: &str| {
            ui.next_size(460, 0);
            ui.text(style | TX_WRAP, s);
        };
        para(TS_BODY, match what {
            What::Terminal => t("Ein Terminal darf dort alles, was der Benutzer dort darf. Deshalb ist es aus, bis es jemand am Gerät selbst einschaltet – von hier aus geht das nicht."),
            What::Drives => t("Das Gerät gibt nicht alles frei. Mit allen Laufwerken kommst du an jede Datei, die der Benutzer dort lesen und ändern darf. Einschalten lässt sich das nur am Gerät selbst."),
        });
        para(TS_BODY, match what {
            What::Terminal => t("In der App dort: „Dieses Gerät“, dann „… darf hier ein Terminal öffnen“ einschalten."),
            What::Drives => t("In der App dort: „Dieses Gerät“, dann „Alle Laufwerke“ anklicken."),
        });
        para(TS_BODY, t("Oder dort in einem Terminal diese Zeile:"));
        para(TS_BODY_STRONG, what.line());
        if a.linux {
            para(TS_CAPTION | TX_SECONDARY, t("Läuft Build Balancer dort als Dienst, etwa auf einem Server: „sudo“ davor setzen."));
        }
        para(TS_CAPTION | TX_SECONDARY, t("Nach ein paar Sekunden geht es hier."));
        if ui.dialog_buttons(Some(t("Zeile kopieren")), None, Some(t("Schließen"))) == DLG_PRIMARY {
            ui.clip_set(CLIP_TEXT, what.line().as_bytes());
            ui.toast(IB_INFO, t("Kopiert"), what.line(), 3000);
        }
        ui.dialog_end();
    }
    if open.get() == 0 {
        g.allow = None;
    }
}

/// what a button's tooltip says while the owner's word is missing
pub fn hint(what: What) -> &'static str {
    match what {
        What::Terminal => t("Auf diesem Gerät noch nicht erlaubt. Klicken zeigt, wie es geht."),
        What::Drives => t("Dieses Gerät gibt keine Dateien frei. Klicken zeigt, wie es geht."),
    }
}
