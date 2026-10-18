# Phone-Connect AW im Snap Store

Snap-Packaging für das PC-Programm unter Linux (durchsuchbar in
Ubuntu/Zorin-„Software“ und über `snap find`).

Bauweg wie bei **notizblock-aw**: `base: core22` + `gnome`-Extension +
`plugin: nil` mit fest eingestelltem Flutter-SDK (`FLUTTER_VERSION`) und
`compression: lzo`. Gebaut wird **lokal in WSL** mit `scripts/snap_bauen.sh`.
Die GitHub-Action ist nur der Notweg.

## Dateien

| Datei | Zweck |
|-------|-------|
| `snapcraft.yaml` | Build-Rezept inkl. Store-Text |
| `gui/phone-connect-aw.desktop` | Desktop-Eintrag |
| `gui/phone-connect-aw.png` | Icon, 256 px (**fehlt noch**, aus dem App-Icon erzeugen) |
| `../scripts/snap_bauen.sh` | lokaler Bau + Upload in WSL |
| `../.github/workflows/snap.yml` | Notweg: Bau/Upload in GitHub Actions, von Hand |
| `../lib/services/linux_snap.dart` | Autostart, echtes Home/Downloads, Plug-Abfrage |

## Platzhalter – vor dem ersten Bau ersetzen

`snap_bauen.sh` und die Action brechen ab, solange einer davon drinsteht.

| Platzhalter | Datei | Wert |
|-------------|-------|------|
| `TODO-BINARY_NAME` | `snapcraft.yaml` | `BINARY_NAME` aus `linux/CMakeLists.txt` |
| `TODO-FLUTTER_VERSION` | `snapcraft.yaml` | lokale Version laut `flutter --version` |
| `TODO-PAKETNAME` | `snapcraft.yaml` (Store-Text) | `applicationId` der Android-App |
| `TODO-WINDOWS-LINK` | `snapcraft.yaml` (Store-Text) | Link zur Windows-Fassung, sonst Zeile löschen |
| `TODO-APPLICATION_ID` | `gui/phone-connect-aw.desktop` | `APPLICATION_ID` aus `linux/CMakeLists.txt` |

Ohne `linux/`-Ordner im Projekt: einmal `flutter create --platforms=linux .`.
Dabei `APPLICATION_ID` von `com.example…` auf etwas Eigenes ändern (z. B.
`at.aw.phoneconnect`) und `BINARY_NAME` notieren.

Kein `msix_version` in `pubspec.yaml`? Dann im Rezept und in `snap_bauen.sh`
die Versionszeile auf `version:` umstellen (steht im Rezept als Kommentar).

Tray ohne `tray_manager`/`system_tray`? Dann `libayatana-appindicator3-dev`,
den Part `appindicator` und die Zeile `LD_LIBRARY_PATH` löschen. Ordnerauswahl über `file_picker`? Dann den
`zenity`-Part einkommentieren (aus pdf-zu-bild).

## Einmaliges Setup

1. **Ubuntu-One-Konto** (snapcraft.io) – schon vorhanden.
2. **Snap-Name registrieren:** `phone-connect-aw` über
   <https://snapcraft.io/register-snap> (geht im Browser von Windows aus).
   Falls vergeben: Namen in `snapcraft.yaml` (`name:` + App-Name + `autostart:`),
   im Dateinamen von `.desktop`/`.png`, in `snap_bauen.sh`, `snap.yml` und
   `linux_snap.dart` ändern.
3. **Store-Zugang in WSL erneuern**, sodass er den neuen Snap einschließt (das
   bisherige Login gilt nur für die dort genannten Snaps):
   ```bash
   snapcraft export-login --snaps=wetter-aw,notizblock-aw,phone-connect-aw \
     --acls package_access,package_push,package_update,package_release ~/.snapcraft-login
   chmod 600 ~/.snapcraft-login      # NIE ausgeben; läuft nach ~1 Jahr ab
   ```
   (Weitere Snaps wie `pdf-zu-bild-und-reader` bei Bedarf in `--snaps` mit
   aufnehmen.)
4. Nur für den Notweg über GitHub: denselben Inhalt als Repo-Secret
   `SNAPCRAFT_STORE_CREDENTIALS` hinterlegen.

## Bauen & veröffentlichen – lokal in WSL

Von Hand (Git Bash; `MSYS_NO_PATHCONV=1`, sonst verbiegt Git Bash den Pfad):

```bash
S=/mnt/c/Users/awurz/Apps/<projekt>/scripts/snap_bauen.sh
MSYS_NO_PATHCONV=1 wsl.exe -d Ubuntu-24.04 -u andi -- bash $S                 # nur bauen
MSYS_NO_PATHCONV=1 wsl.exe -d Ubuntu-24.04 -u andi -- bash $S --hochladen     # bauen + edge
MSYS_NO_PATHCONV=1 wsl.exe -d Ubuntu-24.04 -u andi -- bash $S --nur-hochladen # vorhandene .snap
```

Der erste Bau dauert ~10 min (LXD-Container + Flutter-SDK), danach deutlich
weniger.

**In `Release.ps1`** wie bei notizblock einhängen (dort die Zeilen mit
`$wslSnapSkript`): im Bau-Schritt `snap_bauen.sh` ohne Option (scheitert der
Snap, bricht das Release ab, bevor etwas hochgeladen ist), nach dem
GitHub-Release `snap_bauen.sh --nur-hochladen`.

### Channel hochstufen (Release scharf schalten)

Wenn edge getestet ist (in WSL):

```bash
SNAPCRAFT_STORE_CREDENTIALS=$(cat ~/.snapcraft-login) snapcraft release phone-connect-aw <revision> stable
```

> Canonical prüft Uploads seit 2026 teils **manuell** – die erste Freigabe kann
> etwas dauern.

## Optionale Berechtigungen (Bluetooth, mDNS, USB-Sticks)

`bluez`, `avahi-observe` und `removable-media` verbinden sich **nicht von
selbst** (im snapd-Quellcode geprüft). Solange der Store kein Auto-Connect
gewährt, müssten Nutzer z. B. `sudo snap connect phone-connect-aw:bluez`
eingeben. `LinuxSnap.plugVerbunden('bluez')` erkennt das, und die Oberfläche
kann genau diesen Befehl als Hinweis zeigen.

Auto-Connect beantragen: im Forum <https://forum.snapcraft.io>, Kategorie
**store-requests**, Titel z. B. „Auto-connect request: phone-connect-aw – bluez“,
mit Begründung (Bluetooth als Rückfallweg zum eigenen, gekoppelten Handy).
Erst beantragen, wenn die Funktion unter Linux wirklich gebaut ist.

## Vor dem ersten echten Test prüfen (Zorin)

Der Snap-Bau prüft nur das Paket, nicht das Verhalten. Lokal installiert mit
`snap_bauen.sh --installieren` bzw. aus edge mit
`sudo snap install phone-connect-aw --edge`:

- [ ] Start aus dem Menü; **Tray-Symbol** erscheint, Menü geht
- [ ] Zweiter Start aus dem Menü öffnet das vorhandene Fenster (keine zweite Instanz)
- [ ] **Autostart**-Schalter → neu anmelden → Programm läuft im Tray
- [ ] **Kopplung** im WLAN: Handy findet den PC, sechsstelliger Code stimmt
- [ ] Kopplung über den **Hotspot** des Handys
- [ ] **Zwischenablage** in beide Richtungen, auch wenn das Fenster nicht im
      Vordergrund ist – unter **X11 und Wayland** testen (Zorin:
      Zahnrad auf dem Anmeldebildschirm), siehe `docs/linux-portierung.md`
- [ ] **SMS** erscheint als Benachrichtigung, der Code liegt in der Zwischenablage
- [ ] **Datei Handy → PC** landet im echten `~/Downloads` (nicht unter `~/snap/…`)
- [ ] **Datei PC → Handy** und freigegebener Ordner
- [ ] Mehrere Geräte gleichzeitig, Weiterreichen zwischen ihnen
- [ ] Nach einem Update (neue edge-Revision) ist die Kopplung noch da
- [ ] Mit aktiver Firewall (`sudo ufw enable`): Hinweis im Programm, welcher
      Port freizugeben ist
