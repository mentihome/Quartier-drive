# Am Beet · NEIGHBORS 0.5.0

[Vergleich in Godot ansehen](giessen.mp4) · [Positionen für den Modellwechsel](../../GARTENWEG_050.md) · [Prüfung im Spiel](../../../game/tests/watering_contact.gd)

Links [064a2ba](https://github.com/mentihome/Quartier-drive/commit/064a2ba409973ebc4fde96b5e4e36d06c482fbd9).
Rechts [16f6e99](https://github.com/mentihome/Quartier-drive/commit/16f6e99bc5ad190460ef3a820ac1f17045882920).
Beide Seiten zeigen die erste öffentliche Testfigur in M15 am gleichen Ort
mit den gleichen Eingaben. Die bisherige Figur stand neben der schwebenden
Kanne. Jetzt geht sie zum Beet, geht in die Knie, greift beide Bügel und
giesst die Blume. Die Finger drehen sich mit der Kanne. Die Spielkamera
zeigt die Hände und gibt danach den Blick in Laufrichtung wieder frei.

| Vorher | Nachher |
| --- | --- |
| ![Die Kanne hebt ohne Kontakt ab](vorher-0031.jpg) | ![Beide Hände am Gefäss](nachher-0031.jpg) |
| ![Figur steht neben der Kanne](vorher-0046.jpg) | ![Wasser fällt von der Brause zur Pflanze](nachher-0046.jpg) |
| ![Früheres Ende](vorher-0073.jpg) | ![Kanne abstellen und aufrichten](nachher-0073.jpg) |

## Ablauf und Grenzen

Die Aufnahme verwendet Godot 4.8 unter Linux mit GL Compatibility und
llvmpipe auf der CPU, Stufe 2, je 960 × 540. 99 Bilder je Seite, 15 feste
Bilder pro Sekunde, ohne Ton, 6,6 s. Für die Datei im Repository wurden
beide Seiten auf je 640 × 360 verkleinert. Die Bilder oben behalten die
ursprüngliche Auflösung. Keine Aufnahme eines physischen Android-Geräts.

Das [Aufnahmeskript](../../../tools/watering_reel.gd) setzt den Einstieg
am Beet, die Figur, den Sonnenstand und die Blickrichtung. Die Spiellogik
übernimmt die Begegnung, die Bewegung, das Wasser und die Kamera.
Für den früheren Stand dasselbe Skript über einen absoluten Pfad verwenden.
Die frühere Aktion war kürzer. Die gleich nummerierten Bilder zeigen
deshalb teils verschiedene Phasen. Der Lauf endet mit dem Weggehen.

```bash
export XDG_DATA_HOME=$(mktemp -d) WATER_FRAMES=$(mktemp -d)
godot --path game --rendering-method gl_compatibility --display-driver x11 --resolution 960x540 --audio-driver Dummy --fixed-fps 15 -s "$PWD/tools/watering_reel.gd" --quit-after 225
```

| Feste Bilder pro Sekunde | Gemessene Handpositionen | Grösste Abweichung vom Handziel |
| --- | ---: | ---: |
| 15 | 508 | unter 0,005 mm |
| 30 | 1 014 | unter 0,005 mm |
| 60 | 2 028 | unter 0,005 mm |

Das sind numerische Messungen am Skelett der sechs öffentlichen Figuren.
Die Grenze liegt bei 5 mm. Das Skript prüft die Griffmitten am importierten
Modell und die mittlere Flugbahn bei geneigter Brause. Durchdringungen
einzelner Finger, private Figuren und die angekündigte Metallkanne aus
#10 brauchen eine eigene Sichtprüfung. Die beiden durchgehenden Gartenläufe
mit 80 und 98 cm breiten Prüfkörpern erreichten den Festbaum nach 234,15 und
234,09 Metern. Der befahrbare Kiesweg und die Grafikabnahme bleiben offen.
