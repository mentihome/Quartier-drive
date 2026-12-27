# Kapitel 1 im laufenden Spiel

Aufnahme und Tests zu [#11](https://github.com/mentihome/Quartier-drive/issues/11) und [#5](https://github.com/mentihome/Quartier-drive/issues/5) auf Basis von c507e74. [Spielcode 7f17ba7](https://github.com/mentihome/Quartier-drive/tree/7f17ba796d46e7b65cbe0852cf536137d3b0e837) enthält die Aufnahmefunktion. Grundlage für die Inszenierung sind [Kampagne](https://github.com/mentihome/Quartier-drive/blob/095fa56/docs/story/CAMPAIGN.md) und [Qualitätsziele](https://github.com/mentihome/Quartier-drive/blob/095fa56/docs/QUALITY_TARGETS.md) aus #16.

[Video der Hauptszene](chapter-one.mp4) · [Testauszüge](tests.txt)

Das Video zeigt den Menüeintritt, C00, die Rückgabe der Steuerung und den Weg zum Brief. Ein Schnitt führt zum Aufstellen der Tore, C03 und der ersten Passübung. Der Ausschnitt nutzt den Weg Blau/Raute/Alleine. Der Test läuft auch zwischen den beiden Ausschnitten weiter. Der alternative Weg Gold/Stern/Zusammen prüft das Überspringen von C03.

## Was die Tests zeigen

- Godot 4.8 Stable, Linux x86_64. Alle Tests nutzen die bestehende Hauptszene und generische Rollen. Die Eingaben sind automatisiert. Der Kapiteltest steuert per simulierter Touchbewegung, E/F und Dialogbuttons. Die Spielerfigur läuft durch die Physik der Karte. Die vier Treffer pro Aktivität erfolgen im laufenden Zeitfenster.
- Die erneute Ansprache derselben Figur bringt keinen zweiten Kontakt. Wechsel, Trainingsball, Garage mit Trikotkiste, Speichern, erneutes Instanziieren der Szene, drei Einladungen und beide Entscheidungen führen bis zum ersten Pass. Der Spielstand wird dabei über den bestehenden SaveService neu gelesen.
- Der eigene Filmtest prüft Pause, Escape, Rückkehr zur selben Figur, erneuten Eintritt und gespeicherten Zustand. Der längere Sommer-Test simuliert Orte, Treffer und Tore. Er prüft zusätzlich N03, Fussball, Turnier und freies Spiel. Ein zweiter Lauf mit dem vollständigen Dot-Paket aus #16 erreicht ebenfalls M27.
- Die ARM64-Debug-APK enthält den Filmcode und das bytegleiche Missionsregister. Die Paketkennung und Versionsangabe der Basis bleiben bei der Integration. Signatur und Ausrichtung sind geprüft. Der Export meldete das fehlende Projekticon und beim Beenden eine abgelehnte ADB-Verbindung.
- Die drei getrennten Git-Vergleiche mit #14 (b5273d0), #15 (cc4a504) und #16 (095fa56) ergaben keine Textkonflikte. Eine gemeinsame Laufzeitabnahme aller vier PRs steht aus.

## Grenzen

Die Aufnahme nutzt den öffentlichen Figuren- und Weltstand dieses Branches. Die Figuren bestehen aus einfachen Formen. Blickkontakt entsteht durch Ausrichtung des Körpers. Handkontakt, Ballaufnahme, Werkzeuge, Laub und Schritte sind angenähert. Der Hang zeigt noch die stufigen Rasenflächen der gemeinsamen Basis. Die Filme C01, C02 und C04–C16 bleiben offen. Die Passübung nutzt die vorhandene Timing-Mechanik. Weitere Missionssysteme, Endabnahme des Save-Vertrags, Android-Touch auf Hardware und Leistungsmessungen stehen aus.

## Aufnahme wiederholen

Nur mit öffentlichen Beispieldaten, ohne private Modelle, Musik, Fotos oder benutzerdefinierte Profile aufnehmen. Der Test protokolliert die Startbilder. Der leere Ausgabeordner liegt ausserhalb von game/. Der MP4-Clip ist stumm und wird vom Spiel nicht geladen.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
export NEIGHBORS_FRAMES="$(mktemp -d)"
export LIBGL_ALWAYS_SOFTWARE=1
godot --headless --path game --editor --import --quit
xvfb-run -a -s '-screen 0 1280x720x24 -nolisten tcp' godot \
  --display-driver x11 --rendering-method gl_compatibility --audio-driver Dummy \
  --path game --resolution 960x540 --disable-vsync --fixed-fps 15 \
  -s tests/capture_story.gd
ffmpeg -framerate 15 -i "$NEIGHBORS_FRAMES/%05d.jpg" -an -c:v libx264 \
  -crf 21 -pix_fmt yuv420p -movflags +faststart chapter-one.mp4
```

Der Hauptviewport liefert die Einzelbilder unmittelbar nach dem Zeichnen. Mesa llvmpipe rendert per CPU. Die festen 15 Bilder pro Sekunde bestimmen die Zeitbasis der Aufnahme. Sie lassen keine Aussage über Bildraten auf PC oder Smartphone zu.

## Bildprüfung

| Zeit im Video | Ansicht |
|---|---|
| 00:01 | Beginn C00 nach dem Menü |
| 00:12 | [Mäher und Laubbläser](morning.jpg) |
| 00:18 | [Spielidee am Ball](team.jpg) |
| 00:31 | Rückkehr zur selben gewählten Figur |
| 00:53 | [Turnierbrief und Antwort](letter.jpg) |
| 00:55 | Schnitt zum Ende von M03 |
| 01:07 | [C03 am Tor](pitch.jpg) |
| 01:10 | Übergang zu M04 |
| 01:16 | [Passübung und HUD](training.jpg) |

Im Trainingsbild überschneidet sich die Platzbeschriftung mit der unteren Statuszeile. Für die UI-Abnahme in #13 die Einblendungen im Querformat bei aktiver Passübung prüfen. Die Grenze der Aufnahme liegt bei 960 × 540 Pixeln. Eine physische Touch-Abnahme ist offen.
