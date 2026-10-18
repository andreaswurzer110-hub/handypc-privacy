# PC-Programm unter Linux – was anders ist

Checkliste für die Linux-Fassung des PC-Programms. Grundlage sind die
Funktionen aus der Datenschutzerklärung. Snap-Berechtigungen habe ich im
snapd-Quellcode nachgesehen (Stand Oktober 2026).

Annahme: Das PC-Programm ist wie notizblock eine Flutter-App mit Windows-Ziel.
Linux kommt als weiteres Ziel dazu (`flutter create --platforms=linux .`), das
Protokoll zum Handy bleibt gleich.

## Überblick

| Funktion | Linux / Snap | Berechtigung | Risiko |
|----------|--------------|--------------|--------|
| Verbindung WLAN/Hotspot | wie Windows | `network`, `network-bind` (automatisch) | gering |
| Gerätesuche | eigener UDP-Broadcast: wie Windows. mDNS über Avahi: Zusatz-Plug | ggf. `avahi-observe` (**nicht** automatisch) | gering bis mittel |
| Verschlüsselung (P-256, AES-GCM) | reines Dart läuft überall | – | gering |
| **Zwischenablage** | X11 gut, **GNOME-Wayland eingeschränkt** | – | **hoch** |
| SMS als Benachrichtigung | D-Bus-Benachrichtigungen | `desktop` (über gnome-Extension) | gering |
| Tray-Symbol | AppIndicator; Ubuntu/Zorin zeigen es | `desktop-legacy` (über gnome-Extension) | gering |
| Autostart | `autostart:` im Rezept + `LinuxSnap.autostartSetzen` | – | gering (in notizblock erprobt) |
| Dateien empfangen | ins **echte** `~/Downloads` | `home` (automatisch) | mittel (Falle `HOME`) |
| Freigegebener Ordner | innerhalb von `~` ja, versteckte Ordner nein | `home`, ggf. `removable-media` | gering |
| Schlüssel/Kopplungen speichern | Datei statt Schlüsselbund | – | mittel |
| Bluetooth-Rückfall | BlueZ über D-Bus, eigener Aufwand | `bluez` (**nicht** automatisch) | hoch → später |
| Einzelinstanz | Unix-Socket statt Mutex | – | gering |
| Updates | macht snapd, eigene Update-Prüfung aus | – | gering |
| Kauf/Testzeitraum | bleibt am Handy, PC-Programm gratis | – | keins |

## Zwischenablage (wichtigster Punkt)

**Wayland** (Standard ab Ubuntu 22.04) meldet Änderungen der Zwischenablage nur
an das Programm, das gerade den Tastaturfokus hat. Ein Tray-Programm im
Hintergrund merkt also nicht, dass am PC etwas kopiert wurde. Zum Mitlesen gibt
es die Protokolle `ext-data-control`/`wlr-data-control`. KDE Plasma und
wlroots-Desktops (Sway, Hyprland) bieten sie, **GNOME (Mutter) nicht** –
offener Wunsch seit Jahren
([mutter#524](https://gitlab.gnome.org/GNOME/mutter/-/issues/524)). GNOME-Lösungen
wie GSConnect oder Clipboard Indicator laufen deshalb als Shell-Erweiterung.

Unter **X11** gibt es diese Einschränkung nicht: GTK meldet jede Änderung über
das Signal `owner-change`, auch wenn das Programm im Hintergrund läuft.

Vorgehen:

1. Zuerst unter X11 bauen und testen – das ist der einfache Fall.
2. Unter Wayland testen, ob das Programm über **XWayland** genug sieht:
   `GDK_BACKEND=x11` (im Rezept als Kommentar vorbereitet; notizblock erzwingt
   x11 schon im Runner). Mutter gleicht die Zwischenablage zwischen Wayland und
   XWayland ab. Ob ein X11-Programm im Hintergrund Änderungen aus
   Wayland-Programmen mitbekommt und selbst setzen darf, ist nicht geprüft →
   ausprobieren: PC → Handy und Handy → PC, jeweils mit Fenster im Hintergrund.
3. Rückfall, falls Wayland nicht mitspielt:
   - **PC → Handy:** Tray-Menüeintrag „Zwischenablage ans Handy senden“. Öffnet
     kurz ein kleines Fenster, liest mit Fokus, schließt wieder.
   - **Handy → PC / SMS-Code:** Benachrichtigung mit Knopf „Code kopieren“;
     der Klick bringt das Fenster kurz nach vorn, dann darf es die
     Zwischenablage setzen.
   - In der Oberfläche unter Wayland einen kurzen Hinweis zeigen
     (`LinuxSnap.istWayland`).

Außerdem: Zeilenenden. Wandelt die Windows-Fassung beim Einfügen `\n` in
`\r\n` um, darf Linux das nicht tun.

## Gerätesuche und Verbindung

- `network` + `network-bind` verbinden sich automatisch und reichen für eigenen
  TCP-Server, UDP-Broadcast und Multicast.
- Läuft die Suche über mDNS mit einem Plugin, das unter Linux Avahi über D-Bus
  anspricht (z. B. bonsoir), braucht es `avahi-observe` (suchen) bzw.
  `avahi-control` (anbieten). **Beide verbinden sich nicht automatisch.**
  Einfacher: dieselbe Suche wie unter Windows, falls sie ohne Systemdienst
  auskommt.
- Firewall: Bei Ubuntu/Zorin ist `ufw` meist aus. Ist sie an, kommt das Handy
  nicht durch. In der Hilfe den Port nennen (`sudo ufw allow <port>`).

## Tray, Fenster, Einzelinstanz

- `tray_manager`/`system_tray` brauchen unter Linux `libayatana-appindicator3`.
  Das Rezept bündelt nur die nötigen Bibliotheken (Part `appindicator`).
- Ubuntu und Zorin zeigen AppIndicator-Symbole von Haus aus, reines GNOME
  (Fedora, Debian) nicht. Deshalb muss ein erneuter Start aus dem Menü immer
  das Fenster zeigen.
- Einzelinstanz: statt Windows-Mutex ein Unix-Socket in `XDG_RUNTIME_DIR`
  (im Snap automatisch ein eigener Ordner). Dart kann das direkt:
  `ServerSocket.bind(InternetAddress(pfad, type: InternetAddressType.unix), 0)`.
  Der zweite Start schickt „Fenster zeigen“ und beendet sich.
- Fenster im Snap: die Runner-Änderungen aus notizblock
  (`linux/runner/my_application.cc`) übernehmen – im Snap unter X11 keine
  GTK-Header-Bar, Fenstersymbol direkt aus `$SNAP/meta/gui/…png`. Das hat dort
  den Start messbar beschleunigt (notizblock `snap/README.md`).
- Text mit `\r\n` (z. B. SMS) in `Text`-Widgets kann unter Linux die
  fontconfig-Suche auslösen, die notizblock 2,5 s gekostet hat. Lösung dort:
  Hilfsschrift `NbSteuerzeichen` + `anzeigeText()`.

## Benachrichtigungen

`flutter_local_notifications` nutzt unter Linux `org.freedesktop.Notifications`.
Das erlaubt der `desktop`-Plug der gnome-Extension. Knöpfe in Benachrichtigungen
gehen unter GNOME. Als Symbol den Pfad `$SNAP/meta/gui/phone-connect-aw.png`
oder eine gebündelte Datei angeben, keinen Windows-Ressourcennamen.

## Dateien und Ordner

- **Falle:** Im Snap zeigt `HOME` auf `~/snap/phone-connect-aw/<Revision>`.
  Empfangene Dateien landeten sonst dort, wo sie niemand findet.
  `LinuxSnap.downloadOrdner()` liest den Download-Ordner aus dem echten Home
  (`SNAP_REAL_HOME`).
- `home` erlaubt alles unter `~` **außer versteckten Ordnern** (`~/.irgendwas`).
  Ordner außerhalb (`/mnt/daten`, USB-Sticks) brauchen `removable-media`, das
  sich nicht automatisch verbindet.
- Ordnerauswahl: `file_selector` geht direkt (GTK-Dialog bzw. Portal).
  `file_picker` braucht `zenity` → Part aus pdf-zu-bild übernehmen.
- Pfade nie mit `\` zusammenbauen, immer `package:path`.

## Schlüssel und Kopplungen

- Nutzt die Windows-Fassung `flutter_secure_storage`: Unter Linux braucht das
  den Schlüsselbund über `password-manager-service` – **verbindet sich nicht
  automatisch**. Besser: Datei im Programmordner, Rechte 600
  (`Process.run('chmod', ['600', pfad])`).
- Ablage in `LinuxSnap.revisionsfesterOrdner` (`SNAP_USER_COMMON`): bleibt bei
  Updates und `snap revert` gleich. Sonst fiele man nach einem Revert auf einen
  alten Kopplungsstand zurück.

## Autostart

`autostart: phone-connect-aw.desktop` steht im Rezept, `LinuxSnap.autostartSetzen`
schreibt bzw. löscht die Datei – Muster aus notizblock, dort im Store-Snap
erprobt. `autostartArgument` an den Windows-Schalter anpassen (nur Tray, kein
Fenster).

## Bluetooth-Rückfall – Empfehlung: erste Linux-Fassung ohne

Unter Linux läuft Bluetooth über BlueZ (D-Bus). Für eine RFCOMM-Verbindung wie
unter Windows muss das Programm ein Profil bei BlueZ registrieren – eigener
Code, nicht von der Windows-Fassung übertragbar. Dazu kommt der Plug `bluez`,
der sich nicht automatisch verbindet (Auto-Connect beim Store beantragen, siehe
`snap/README.md`). WLAN und Hotspot decken den Normalfall ab. Bluetooth lieber
in einer späteren Version, den Schalter unter Linux bis dahin ausblenden.

## Updates

snapd aktualisiert selbst (prüft viermal am Tag). Eine eigene
Update-Prüfung oder ein Update-Knopf der Windows-Fassung gehört unter Linux
ausgeblendet. Läuft das Programm durchgehend im Tray, verschiebt snapd das
Update und meldet „zum Aktualisieren schließen“ (bis zu 14 Tage) – das ist
normal.

## Außerhalb des PC-Programms

- **Android-App:** Texte mit „Windows-PC“ auf „PC (Windows oder Linux)“
  ändern. Wo die App auf das PC-Programm verweist, den Snap-Link
  `https://snapcraft.io/phone-connect-aw` dazunehmen.
- **Play-Store-Eintrag** (und ggf. Microsoft Store): Linux erwähnen, sobald der
  Snap auf stable ist.
- **Datenschutzseite:** Die Linux-Ergänzung liegt in diesem Repo auf dem Branch
  `claude/phone-connect-linux-snap-a6i3qr`. Mit dem Linux-Start nach `main`
  mergen.
