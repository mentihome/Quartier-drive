# Zwei Mikrofone am Quartierfest

[Vorher · 8b96ba1](vorher.mp4) · [Nachher · a6bb97b](nachher.mp4) · [Wahl der Besetzung und kompletter Schlussfilm](../finale-050/README.md)

Im ersten Bild steht die zweite Stimme im violetten Shirt links im Bild. Ab Sekunde 4 fragt dieselbe Figur nach einer zweiten Bühne. Früher stand sie für diese Zeile plötzlich am Trampolin. Jetzt bleibt sie auf der Bühne und schaut zur Antwort ins Publikum. Wer beide Sprecher für das Duett wählt, hört den Wortwechsel auf der Bühne. Ohne einen der beiden im Duett findet das Gespräch auf dem Rasen statt.

| Vorher | Nachher |
| --- | --- |
| ![Die zweite Hand schwebt neben dem Ständer](vorher-0020.jpg) | ![Beide Hände greifen um die Ständer](nachher-0020.jpg) |
| ![Beim Schnitt steht dieselbe Figur auf dem Rasen](vorher-0073.jpg) | ![Die Figur spricht am Mikrofon weiter](nachher-0073.jpg) |

## Prüfung im gemeinsamen Spiel

Godot 4.8 Stable, sechs öffentliche erwachsene Rollen. Die Aufnahme startet mit einem vorbereiteten M27-Spielstand. Der Vergleich verwendet die Spieldaten des vorherigen Windows-Exports und das geänderte Projekt unter Linux mit Mesa llvmpipe und GL Compatibility. Beide Ausschnitte stammen aus dem Hauptfenster, ohne Musik oder Sprachdateien. Je 144 Bilder, 960 × 540, feste 15 Bilder/s. Die Simulation läuft nach dem Sprung auf C16 bei 11,28 s bis 21,25 s ohne weiteren Sprung. Erster gespeicherter Frame bei 11,747 s. Die Aufnahme diente der Bildprüfung.

```sh
export XDG_DATA_HOME="$(mktemp -d)" FINAL_VIEWS="$(mktemp -d)" LEVEL=1
godot --path game --rendering-method gl_compatibility --resolution 960x540 \
  --fixed-fps 15 --disable-vsync --audio-driver Dummy -s tests/final_reel.gd -- --duet
ffmpeg -framerate 15 -i "$FINAL_VIEWS/%04d.jpg" -c:v libx264 -crf 23 -pix_fmt yuv420p duet.mp4
```

Die Messungen verwenden frische Spielverzeichnisse und die Tests unter `game/tests/`.

- `microphone.gd` prüft beide Ständer in C09 und die tatsächlich verformte rechte Hand in C16. Sechs Rollen auf beiden Seiten, danach die Blickpartner, Standorte und Kamera für 30 Duette und sechs Solos. Der Test setzt die Rollen dafür direkt. Die reguläre Auswahl bietet die passendsten verfügbaren Partner an.
- Pro Skelettakt wird der nächste Handvertex in einem 148 mm hohen Bereich des Ständers gesucht. Der Abstand zur Achse lag in der Folge C09 → C16 bei 15,07 bis 17,29 mm für 16 mm Radius. 1’720, 3’424 und 6’844 Messungen bei festen 15, 30 und 60 Bildern/s. Der direkte Einstieg in C16 ergab minimal 14,19 mm. Die Messung erfasst weder sämtliche Dreiecke noch die Druckverteilung.
- `stage_reel.gd -- --role=0` bis `--role=5` spielt M15 per Zeigereingabe und prüft C08, das Speichern und die Rückkehr in die Bewegung. Der geringste projizierte Abstand zwischen Gesichtsmitte und Mikrofon stieg bei Rolle 3 von 1,270 auf 1,319 Gesichtsradien. Je 260 Posen, mindestens 45 logische Pixel zwischen Knöchel und Bedienfeld.
- `finale.gd`, `local_speech.gd`, `story_film.gd`, `grill_contact.gd`, `save_integrity.gd` und `equipment.gd` bestanden. Beide Wege in `campaign_walk.gd` führten vor der letzten Korrektur der Probenkamera über M01–M27 ins freie Spiel und zu N03. Der Paketbericht zum jeweiligen Commit dokumentiert die Wiederholung.

## Modellübergabe und Grenzen

Der Stand aus #33 lässt sich auf Git-Ebene ohne Konflikt mit dem Filmcode zusammenführen. Das separate Modellpaket wurde nicht mitgeliefert. Vor einer Übernahme sind Handoberfläche, Reichweite, Blick und Verdeckung für jede Detailstufe neu zu messen. Derzeit bestimmen feste Bühnenmarken die Handführung. Die Höhe der Mikrofonkapsel ist noch nicht an die Mundhöhe angepasst. Fotorealismus, private Figuren, Leistung auf Zielgeräten und ein Update eines persönlichen Android-Spielstands bleiben offen.

Seit 41deae3 prüft der öffentliche Export vor dem Start von Godot alle 15 Rollen gegen die freigegebenen Prüfsummen. Zusätzliche Dateien unter `game/cast` wie der lokale Versuch aus #33 stoppen diesen Export. Die Prüfung verändert keine Modelle. Das Build-Manifest vergleicht die vollständigen Ressourcen in APK und Desktop-Paket mit dem geprüften Kader. Lokale Atelier-Zuordnungen und bestehende Spielstände bleiben erhalten.
