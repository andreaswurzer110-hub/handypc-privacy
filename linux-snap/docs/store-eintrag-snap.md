# Store-Eintrag Snap Store – Phone-Connect AW

Titel, Kurzbeschreibung, Beschreibung, Website und Kontakt stehen in
`snap/snapcraft.yaml` und gehen bei jedem Upload mit in den Store (wie bei
notizblock). Der Snap Store hat **nur eine** Beschreibung, keine
Sprachfassungen. Deutsch wie bei notizblock; die englische Fassung unten ist
für den Fall gedacht, dass der Eintrag englisch werden soll.

## Im Dashboard (snapcraft.io → My snaps → phone-connect-aw → Listing)

| Feld | Wert |
|------|------|
| Kategorie | Utilities (Haupt), Productivity |
| Lizenz | Proprietary |
| Website / Datenschutz | https://andreaswurzer110-hub.github.io/handypc-privacy/ |
| Kontakt | andi-w-apps@tuta.com |
| Icon | aus `snap/gui/phone-connect-aw.png` (wird mit hochgeladen) |
| Bildschirmfotos | PC-Fenster unter Linux: Gerätliste, Kopplung mit Code, SMS-Benachrichtigung, Tray-Menü |

Bildschirmfotos erst von der echten Linux-Fassung machen (z. B. in Zorin), keine
Windows-Bilder.

## Englische Fassung (optional)

**Summary** (max. 78 Zeichen):

> Connect your Android phone to your PC: clipboard, SMS codes and files

**Description:**

```
Phone-Connect AW connects your Android phone with your Linux PC – directly,
encrypted and without any server on the internet.

What Phone-Connect AW does:
- Shared clipboard: copy on the phone, paste on the PC – and vice versa
- Read incoming SMS on the PC; confirmation codes go straight to the clipboard
- Send files in both directions
- Connect several PCs and phones at the same time
- Runs quietly in the background and can start when you log in

Private and secure
All content travels only directly between your phone and your own paired PCs
– on the same Wi-Fi or via the phone's hotspot. The connection is end-to-end
encrypted (P-256 key exchange, AES-256-GCM). On first connection you compare a
six-digit code on both devices. No ads, no tracking, no account, no developer
server.

How it works
1. Install Phone-Connect AW on your phone from Google Play:
   https://play.google.com/store/apps/details?id=TODO-PAKETNAME
2. Start this program on your PC.
3. Pair phone and PC, compare the code – done.

The PC program is free. You can try the Android app for 40 days; after that a
one-time purchase in Google Play unlocks the connection.

Also available for Windows: TODO-WINDOWS-LINK

Privacy: https://andreaswurzer110-hub.github.io/handypc-privacy/

Developed by Andreas Wurzer with Claude Code. Code and texts are partly
AI-generated and reviewed by the developer.
```

## Beim Start auf stable außerdem anpassen

- Play-Store-Beschreibung der Android-App: „Windows“ → „Windows und Linux“,
  Snap-Link `https://snapcraft.io/phone-connect-aw`.
- Datenschutzseite: Branch `claude/phone-connect-linux-snap-a6i3qr` im Repo
  `handypc-privacy` nach `main` mergen (nur `index.html`, siehe
  `linux-snap/README.md` dort).
