# Linux / Snap Store – Vorlage für Phone-Connect AW

Vorbereitet in einer Cloud-Sitzung. Der Quellcode des PC-Programms liegt nicht
auf GitHub, deshalb steht hier alles als **Vorlage zum Hineinkopieren** in das
App-Projekt. Rezept, Bauskript und Workflow folgen deinen erprobten Snaps
(notizblock-aw, pdf-zu-bild-und-reader).

**Annahme:** Das PC-Programm ist eine Flutter-App (wie notizblock). Ist es
etwas anderes, ändert sich nur der Build-Part im Rezept – Store-Text,
Desktop-Datei, Skripte und die Linux-Checkliste bleiben gültig.

## Inhalt → Ziel im App-Projekt

| Hier | Ins App-Projekt nach |
|------|----------------------|
| `snap/snapcraft.yaml` | `snap/snapcraft.yaml` |
| `snap/gui/phone-connect-aw.desktop` | `snap/gui/` |
| `snap/README.md` | `snap/README.md` (Setup, Bauen, Testliste) |
| `scripts/snap_bauen.sh` | `scripts/snap_bauen.sh` |
| `.github/workflows/snap.yml` | `.github/workflows/snap.yml` (Notweg) |
| `lib/services/linux_snap.dart` | `lib/services/linux_snap.dart` |
| `docs/linux-portierung.md` | `docs/` – **was das Programm unter Linux anders machen muss** |
| `docs/store-eintrag-snap.md` | `docs/` – Store-Texte, Dashboard-Felder |

## Reihenfolge

1. Dateien ins App-Projekt kopieren; Icon `snap/gui/phone-connect-aw.png`
   (256 px) aus dem App-Icon erzeugen.
2. `flutter create --platforms=linux .`, falls es noch keinen `linux/`-Ordner
   gibt; `APPLICATION_ID` anpassen.
3. Platzhalter `TODO-…` ersetzen (Tabelle in `snap/README.md`).
4. `docs/linux-portierung.md` durchgehen: **Zwischenablage unter Wayland**,
   Download-Ordner im Snap, Schlüssel-Ablage, Autostart, Einzelinstanz.
   `linux_snap.dart` deckt Autostart, echtes Home/Downloads und die
   Plug-Abfrage ab (getestet mit Dart 3, Snap- und Nicht-Snap-Umgebung).
5. Snap-Name `phone-connect-aw` registrieren, Store-Login in WSL erneuern
   (`snap/README.md`, „Einmaliges Setup“).
6. In WSL bauen, lokal installieren, Testliste in `snap/README.md` abhaken.
7. Nach edge hochladen, auf Zorin testen, dann stable.
8. Mit dem Start: Datenschutz-Commit dieses Branches nach `main` mergen,
   Play-Store-Text und Android-App-Texte um Linux ergänzen.

## Was in diesem Repo bleibt

`main` dieses Repos ist die live geschaltete Datenschutzseite. Der Branch
enthält zwei Commits:

- **Datenschutz** (`index.html`): Linux-PCs ergänzt, Deinstallation mit
  `snap remove --purge` (ohne `--purge` hebt snapd 31 Tage lang eine
  Sicherungskopie auf). Erst mit dem Linux-Start mergen.
- **Dieser Ordner** `linux-snap/`: gehört ins App-Projekt, nicht auf die
  Datenschutzseite – beim Mergen weglassen (z. B. nur den Datenschutz-Commit
  übernehmen).
