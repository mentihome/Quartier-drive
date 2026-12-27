# Testversion 0.5.0 · Gemeinsame Spielwelt und Training

Spielcode, Screenshots, Clip und lokales Android-Paket stammen aus [084b641bcfe91c87e52d806b0929c0bdbef3e341](https://github.com/mentihome/Quartier-drive/commit/084b641bcfe91c87e52d806b0929c0bdbef3e341). [PR #17](https://github.com/mentihome/Quartier-drive/pull/17) enthält #7 afd387d, #14 d14e63d, #15 5d0dced und #16 698482c auf c507e74. Dokumentation und Belege kommen nach dem Spielcommit.

[Trainingsvideo öffnen · 19,87 s](training.mp4) · [Prüflog](tests.txt) · [Entwicklungsstand](../../../DEVELOPMENT_STATUS.md)

| C00 · Anfahrt | Rasenpflege |
|---|---|
| ![Anfahrt](01-street.jpg) | ![Morgen](02-morning.jpg) |
| ![Ball](03-ball.jpg) | ![Dialog](04-dialog.jpg) |
| ![Kiste in der Garage](05-kit.jpg) | ![Nach dem Verlassen](06-outside.jpg) |
| ![C03 am Platz](07-goals.jpg) | ![Erster Pass](08-pass.jpg) |

## Was wurde geprüft?

[GitHub Actions 52141266834](https://github.com/mentihome/Quartier-drive/actions/runs/52141266834) erfolgreich. Lokal bestanden zehn Python-Tests und 14 isolierte Godot-Prüfungen. Zusätzlich bestanden beide Modellprüfungen und der gerenderte Kapitelweg.


- Die acht Frames stammen aus dem Durchlauf von `chapter_one.gd` mit regulärer Hauptszene, geskriptetem Touch-Drag, Tastaturereignissen und Dialogknöpfen. Kein Teleport auf dem Kapitelweg. Der Test wechselt die Figur, lädt die getragene Kiste in der Garage, entscheidet sich in beiden Varianten, prüft C03 mit und ohne Skip und erzielt den ersten Pass. C00 prüft zusätzlich Pause, Abbruch, Rückkehr und erneuten Start. Die Routenprüfung setzt die Filmzeit gezielt bei Tageslicht und nachts.
- Der stumme Clip nutzt die gleiche Hauptszene. `training.gd` setzt den Anfangsfortschritt auf M04, startet die Übungen direkt und nutzt Bewegungsvektor und Aktion. Der Ball erreicht den Mitspieler, durchläuft die drei Markierungen und überquert die Torlinie. Nach einer Wiederholung folgen Pass mit Spielerübernahme und ein zweites 3-gegen-3-Trainingsspiel bis zum Ergebnis. Keine eingesetzten Tore im Clip. Der direkte Schuss ab Anstoss ist derzeit sehr stark.
- `derby.gd` setzt den M05-Start, löst die Kontrollpunkte aus und simuliert beide Spielausgänge für die Kontenprüfung. `summer.gd` prüft bis M27 mit gesetzten Spielerpositionen, Timing- und Torereignissen. Dies belegt die Fortschrittslogik. Eine menschliche Kampagnenabnahme steht aus.
- `save_integrity.gd` reproduziert #8 einschliesslich fehlendem selected, simuliert ein blockiertes Schreibziel, prüft den Originalerhalt, das Backup, ungültige Raum- und Itemdaten und ein separates synthetisches V1-Verzeichnis. Die alte Modellreferenz bleibt dort unverändert. `recovery.gd` prüft das gleiche Profil und Touch-Eingaben.
- Die öffentliche Fassung verwendet Platzhalterfiguren. Separate lokale Prüfungen mit Blender 4.3.2 und den fiktiven [Testprofilen](../../characters/README.md) liefen einmal mit drei und einmal mit zwölf Modellen. Die Werkstatt wurde separat im Verlauf der Integration geprüft. Die Modelle gehören nicht zur APK.

## Android

Godot 4.8 stable 6b1d9928d, ARM64-Debug, Paket `ch.mentihome.quartierdrive`, Versionscode 5. Für den Export wurde nur das Git-Verzeichnis `game/` am bezeichneten Commit in ein leeres temporäres Verzeichnis extrahiert. Der Inhaltscheck lässt nur die Quartier- und Missions-JSON zu und sucht nach privaten Verzeichnissen, Testdaten, Modellen und Schlüsseln.

Lokale APK SHA-256 `fdd7390ebbcc212a636c08fcd934ea44f33e67c31a9bfe55d58baab15649ec7c`. Signaturen v2/v3 und 16-KiB-Ausrichtung geprüft. App-ID und Zertifikat stimmen mit der lokal gebauten Vergleichs-APK 0.4.0 (Code 4) überein. Die CI erstellt eigene Debug-Schlüssel. Der Hash und die Update-Kompatibilität gelten ausschliesslich für das lokale Paar. Vor einem realen Update erst Spielstand sichern und Zertifikate vergleichen. Keine Deinstallation zum Umgehen eines Signaturfehlers.

Kein angeschlossenes Android-Gerät. Installation, Upgrade mit Datenübernahme, Touch auf Hardware, GPU-Leistung, p95-Framezeiten und thermische Stabilität bleiben offen. Desktop-Test unter Linux mit X11, Mesa llvmpipe und GL Compatibility, 960 × 540. Der feste Simulationstakt ist kein Leistungsnachweis.

## Nachstellen unter Linux

Godot 4.8, Java 17, Android-Exportvorlagen und SDK wie im [Workflow](../../../.github/workflows/android.yml). Leere Profile und ein leeres Aufnahmeverzeichnis verwenden.

```bash
python -m unittest discover -s tests -v
GODOT=godot bash tools/check_game.sh
for kind in integration drills; do
    frames=$(mktemp -d)
    NEIGHBORS_FRAMES="$frames" XDG_DATA_HOME=$(mktemp -d) godot --path game \
        --rendering-method gl_compatibility --resolution 960x540 --fixed-fps 15 \
        --audio-driver Dummy --disable-vsync -s "tests/capture_$kind.gd"
    echo "$frames"
done
ffmpeg -framerate 15 -i "$frames/%05d.jpg" -an -c:v libx264 -crf 21 -pix_fmt yuv420p -movflags +faststart training.mp4
mkdir -p game/build
godot --headless --path game --export-debug Android build/NEIGHBORS.apk
bash tools/check_android.sh game/build/NEIGHBORS.apk
```

## Frühere Integrationsprüfungen

Jeweils isolierter Quellstand, Python, Import, Start und enthaltene Kernprüfungen. APK-Signatur trotz früherer Symbolmeldung gültig. Die historischen Stände sind keine Auslieferungen.

| Stand | Befund |
|---|---|
| c507e74, e34dbdb, 679165a | Basistests und schrittweise ergänzte Save- und Storytests erfolgreich. Android meldete ein fehlendes Projektsymbol. |
| 3af3943, 5209c7f, 5177e60 | Nicht endliche Radtransformation bei Filmzeit null, veraltete Dialogwahl im Figurentest und fehlendes Symbol. |
| f961bf8 | Film und Symbol korrigiert. Der alte Figurentest scheiterte weiterhin an der Dialogwahl. |
| 51d5fda | Figurentest angepasst. [CI erfolgreich](https://github.com/mentihome/Quartier-drive/actions/runs/52139631384). |
| e1da5a3 | [CI erfolgreich](https://github.com/mentihome/Quartier-drive/actions/runs/52140674570). Lokale Wiederholungen zeigten einen zeitabhängig blockierten Direktweg am Baum. In der Aufnahme überlagerte Wechseln den Kamerahinweis. |
| 30947f3 | Test läuft um den Stamm, nähert sich bewegten NPCs bis zur Interaktionsdistanz und prüft den unteren Rand des Bedienfelds. |
| 084b641 | Zweiten Weltstand integriert. StoryFilm liest die Zeitvorgaben und Routen aus dem Quartier. Die Kamera wird nur durch StoryFilm gesetzt. |
