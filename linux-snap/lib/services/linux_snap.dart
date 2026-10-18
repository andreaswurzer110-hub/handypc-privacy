import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// Linux- und Snap-Besonderheiten des PC-Programms an einer Stelle.
///
/// Vorlage aus der Snap-Vorbereitung (handypc-privacy, Ordner `linux-snap/`).
/// Der Autostart folgt notizblock (`lib/services/autostart_service.dart`,
/// Snap-Zweig) – dort im Store-Snap erprobt. Hintergründe zu jedem Punkt:
/// `docs/linux-portierung.md`.
class LinuxSnap {
  LinuxSnap._();

  /// Läuft das Programm als Snap?
  static bool get istSnap =>
      Platform.isLinux && Platform.environment.containsKey('SNAP');

  /// Läuft die Sitzung unter Wayland (Standard ab Ubuntu 22.04)? GNOME lässt
  /// unter Wayland normale Programme die Zwischenablage nur mit Fokus lesen –
  /// das Mitlesen im Hintergrund braucht dort einen anderen Weg.
  static bool get istWayland =>
      Platform.isLinux &&
      (Platform.environment['XDG_SESSION_TYPE'] == 'wayland' ||
          (Platform.environment['WAYLAND_DISPLAY'] ?? '').isNotEmpty);

  // --- Ordner ---

  /// Das echte Home des Nutzers. Im Snap zeigt `HOME` auf
  /// `~/snap/phone-connect-aw/<Revision>` – für alles, was der Nutzer sehen
  /// soll (empfangene Dateien, freigegebener Ordner), ist das falsch.
  static String get echtesHome =>
      Platform.environment['SNAP_REAL_HOME'] ??
      Platform.environment['HOME'] ??
      '/';

  /// Ordner für empfangene Dateien: der Download-Ordner aus
  /// `~/.config/user-dirs.dirs` des echten Homes (auf deutschen Systemen
  /// meist ebenfalls „Downloads“), sonst `~/Downloads`.
  static Future<String> downloadOrdner() async {
    final home = echtesHome;
    try {
      final dirs = File(p.join(home, '.config', 'user-dirs.dirs'));
      if (await dirs.exists()) {
        for (final zeile in await dirs.readAsLines()) {
          final m = RegExp(r'^XDG_DOWNLOAD_DIR="(.*)"\s*$').firstMatch(zeile);
          if (m != null) return m.group(1)!.replaceFirst(r'$HOME', home);
        }
      }
    } catch (e) {
      debugPrint('user-dirs.dirs lesen fehlgeschlagen: $e');
    }
    return p.join(home, 'Downloads');
  }

  /// Ordner für Daten, die bei Snap-Updates NICHT mitwandern sollen – v. a. der
  /// eigene Schlüssel und die gekoppelten Geräte. snapd legt bei jedem Update
  /// eine Kopie von `SNAP_USER_DATA` für die neue Revision an; ein `snap revert`
  /// holt die alte Kopie zurück, samt dem Kopplungsstand von damals.
  /// `SNAP_USER_COMMON` gilt für alle Revisionen. Außerhalb des Snaps null →
  /// den bisherigen Ordner nehmen.
  static String? get revisionsfesterOrdner =>
      istSnap ? Platform.environment['SNAP_USER_COMMON'] : null;

  // --- Optionale Snap-Plugs ---

  /// Ist ein optionaler Plug verbunden (z. B. `bluez`)? Optionale Plugs
  /// verbinden sich nicht von selbst; ohne Verbindung scheitert der Zugriff
  /// stumm. Damit lässt sich in der Oberfläche ein Hinweis zeigen:
  /// „Bluetooth freischalten: sudo snap connect phone-connect-aw:bluez“.
  /// Außerhalb des Snaps immer true.
  static Future<bool> plugVerbunden(String plug) async {
    if (!istSnap) return true;
    try {
      // Exit-Code 0 = verbunden, 1 = nicht verbunden. Darf jede Snap-App.
      final r = await Process.run('snapctl', ['is-connected', plug]);
      return r.exitCode == 0;
    } catch (e) {
      debugPrint('snapctl is-connected $plug fehlgeschlagen: $e');
      return false;
    }
  }

  // --- Autostart ---

  // Snap: muss exakt der `autostart:`-Property im snapcraft.yaml entsprechen
  // und unter SNAP_USER_DATA liegen. snapd liest sie bei der Anmeldung und
  // startet die App sandbox-sicher.
  static const String _autostartDatei = 'phone-connect-aw.desktop';

  /// Schalter, mit dem der Autostart das Programm startet (nur Tray, kein
  /// Fenster) – an den Schalter der Windows-Fassung anpassen.
  static const String autostartArgument = '--autostart';

  static String? get _autostartPfad {
    if (!Platform.isLinux) return null;
    if (istSnap) {
      final base = Platform.environment['SNAP_USER_DATA'];
      if (base == null) return null;
      return p.join(base, '.config', 'autostart', _autostartDatei);
    }
    // Ohne Snap (z. B. entpacktes Linux-Bundle): normaler XDG-Autostart.
    final cfg = Platform.environment['XDG_CONFIG_HOME'] ??
        p.join(Platform.environment['HOME'] ?? '/', '.config');
    return p.join(cfg, 'autostart', _autostartDatei);
  }

  static Future<bool> autostartAktiv() async {
    final pfad = _autostartPfad;
    if (pfad == null) return false;
    return File(pfad).exists();
  }

  static Future<void> autostartSetzen(bool an) async {
    final pfad = _autostartPfad;
    if (pfad == null) return;
    final datei = File(pfad);
    try {
      if (!an) {
        if (await datei.exists()) await datei.delete();
        return;
      }
      // Im Snap nutzt snapd nur die Exec-ARGUMENTE; den Befehl ersetzt es
      // durch den App-Wrapper. Ohne Snap muss der echte Pfad drinstehen.
      final befehl = istSnap ? 'phone-connect-aw' : Platform.resolvedExecutable;
      final inhalt = '''
[Desktop Entry]
Type=Application
Name=Phone-Connect AW
Comment=Verbindung zum Handy im Hintergrund
Exec=$befehl $autostartArgument
Icon=phone-connect-aw
Terminal=false
X-GNOME-Autostart-enabled=true
''';
      await datei.parent.create(recursive: true);
      await datei.writeAsString(inhalt);
    } catch (e) {
      debugPrint('Autostart ${an ? 'aktivieren' : 'deaktivieren'} fehlgeschlagen: $e');
    }
  }
}
