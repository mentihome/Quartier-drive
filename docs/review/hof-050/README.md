# Vom Garagenhof zum Festbaum

[Sieben Sekunden im direkten Vergleich](vorplatz.mp4) · [Weg und Bedienung](../../GARTENWEG_050.md)

Godot 4.8 mit den öffentlichen Figuren und einer leeren Testumgebung. Die
Bilder vergleichen die tatsächliche Spielkamera auf Linux mit llvmpipe.
Die Spieldaten für den Hof und die Gärten stammen aus den APK-Exporten.
Die Aufnahmen beginnen mit vorbereiteter M15, gleichem Wetter, Tageszeit,
Ort und Blickrichtung. Die Interaktionen laufen über die normale Spielaktion.

| Ort | 30c0019 | cdcf614 |
| --- | --- | --- |
| Pizzaofen | ![Hang](ofen-before.jpg) | ![Backen](ofen-after.jpg) |
| Badefass | ![Haus](fass-before.jpg) | ![Düsen an](fass-after.jpg) |
| Auslauf | ![Garten](hasen-before.jpg) | ![Füttern](hasen-after.jpg) |
| Festwiese | ![Wiese](wiese-before.jpg) | ![Schaukeln am Baum](wiese-after.jpg) |

## Der Vorplatz

| 5756a6d | cdcf614 |
| --- | --- |
| ![Schuhe im Boden](garage-before.jpg) | ![Stand auf Asphalt](garage-after.jpg) |

Der Film zeigt links den früheren und rechts den korrigierten Bodenkontakt.
105 Bilder pro Seite, 15 feste Bilder pro Sekunde, stumm. Die 30
protokollierten Positionen der Spielerkapsel stimmen überein. Die Messung
der Bildrate am Zielgerät steht aus.

## Die Getränkekiste

Der [CI-Lauf zu cdcf614](https://github.com/mentihome/Quartier-drive/actions/runs/52510956714/job/162456577680)
fand einen Folgefehler. Bei Figur 2 sank die Kiste beim Abstellen durch den
Belag. Im letzten Moment vor dem Loslassen betrug die Abweichung vom Griff
18,44 mm. Mit den exportierten Spieldaten liess sich derselbe Wert reproduzieren.

Seit beef1c9 liegen Gegenstände beim Abstellen mindestens auf dem Asphalt.
Der Test der sechs Erwachsenen bei 60 Simulationsschritten pro Sekunde
blieb unter der bestehenden Grenze von 5 mm. Alle 14 Varianten aus der
regulären Prüfreihe bestanden einschliesslich der gedrehten Kiste. Eine
alte, um 90 Grad gedrehte Kiste wird beim Laden auf den Belag gehoben.
Original und Sicherung blieben im Menü bytegleich.

## Die letzten fünf Sekunden von C00

| cdcf614 | 5f66721 |
| --- | --- |
| ![Sicht hinter dem Baum](c00-before.jpg) | ![Spieler und Weg](c00-after.jpg) |

Links ist ein Einzelbild aus dem vollständig durchgelaufenen Intro zu sehen.
Rechts zeigt die Engine die korrigierte Szene bei Sekunde 26, direkt mit der
Filmsteuerung aufgerufen. Die Kamera senkt sich jetzt über der Spielkamera
ab. Der Test prüft 31 Positionen, den endgültigen Blickwinkel und die Rückgabe
der Steuerung. Die Hände am Mäher und an den Gartenobjekten, die endgültigen
Figuren und der Vergleich auf Geräten bleiben offen.
