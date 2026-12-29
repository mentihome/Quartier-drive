# Ballannahme nach der Abwehr

[Zwei Godot-Aufnahmen in Zeitlupe](vergleich.mp4) · [Seitenansicht](seite.jpg) · [Aufnahmeskript](../../../tools/wing-proof/return_reel.gd)

![Rückpraller aus der Draufsicht. Links steckt der Schuh im Ball. Rechts steht er daneben.](oben.jpg)

## Im Heimderby

Wer kurz vor dem Torschuss den Ball verliert, kann einen schnellen Rückpraller mit einem neuen Schuss annehmen. Beim Wechsel vom Lauf zum Schuss erreichte der abgewehrte Ball den Fuss schon während des Ausholens. Der Schuh drang dabei kurz in den Ball ein. Beim Abschuss wenige Physikschritte später war das Problem bereits vorbei.

Bei einem schnellen Rückpraller prüft das Spiel, wo Ferse und Fussspitze der gesteuerten Figur liegen. Kommt der Ball dem Schuh zu nahe, beugt sich das Bein. Ober- und Unterschenkel behalten ihre Länge. Die Korrektur verändert weder Ballgeschwindigkeit noch Spielerkollision noch die Zeit im Spiel. Beim Abbruch, Wechsel und Abschuss endet die Annahme.

## Aufnahme

Links steht `eca9746e177c34dd6108dd1be8633e570504101a`. Rechts ist die Beinbewegung aus `eeb4cf243e04c9b35e4b62647b981e1dd3362a35` zu sehen. Die Aufnahmen stammen aus dem Test der Bewegung vor der abschliessenden Umstellung auf den Radius der geladenen Kugel und der zusätzlichen Abfrage der aktiven Animation. Die öffentliche Kugel hat in beiden Fällen 22 cm Radius.

Jeder Film beginnt im M06-Testprofil nach zwei normalen Abschlüssen mit Rolle 4. Die Figur läuft 66 Physikschritte nach vorne und tippt E. Die Zielrichtung der Abwehr hängt von der Zeit ab. Deshalb sind die Ballpositionen der beiden Versuche geringfügig verschieden. Die Abstände unten gelten jeweils für den ersten Physikschritt nach dem Tastendruck.

| Kamera | Vorher | Mit Korrektur | Unterschied der Ballpositionen |
|---|---:|---:|---:|
| Oben | 83,3 mm Überschneidung | 2,6 mm Abstand | 0,14 mm |
| Seitlich | 100,3 mm Überschneidung | 2,7 mm Abstand | 0,03 mm |

Gemessen wurde der Abstand vom nächsten abgetasteten Schuhpunkt zur Ballmitte abzüglich des Radius. Die gelbe Kontur bleibt als Spielhilfe sichtbar, wenn der Ball teilweise verdeckt ist. Die Messung betrifft die dreidimensionale Oberfläche. Zwischen zwei Messpunkten sowie an Schienbein oder Kleidung können weiterhin Überschneidungen auftreten.

## Nachstellen

Öffentlicher Checkout unter Linux, Godot 4.8 und eine grafische Sitzung. Für beide Stände dasselbe Aufnahmeskript mit absolutem Pfad verwenden. Für die zweite Ansicht `--top` durch `--side` ersetzen. Pro Lauf ein neues Testprofil und Bildverzeichnis wählen. Je Seite 18 Bilder mit 60 Physikschritten pro Spielsekunde, im Vergleich mit 20-facher Zeitlupe. Kein Ton.

```bash
XDG_DATA_HOME="$(mktemp -d)" NEIGHBORS_FRAMES="$(mktemp -d)" "$GODOT" --path game -s "$PWD/tools/wing-proof/return_reel.gd" --resolution 960x540 --rendering-method gl_compatibility --display-driver x11 --audio-driver Dummy --fixed-fps 60 --disable-vsync --quit-after 820 -- --top
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path game --fixed-fps 60 -s tests/shot_feet.gd --quit-after 2600
```

## Weitere Prüfungen

Der erweiterte Test beginnt acht Schritte vor der Eingabe und endet sechs Schritte nach dem Abschuss. In drei Läufen mit je sechs Rollen, drei Situationen und 426 Messzeitpunkten betrugen die tiefsten Überschneidungen 4,4 mm, 9,2 mm und 6,6 mm. Die Toleranz beim Abschuss bleibt 30 mm. Dieselbe Grenze gilt für das Eindringen des Schuhs im gesamten gemessenen Verlauf. Abbruch und Wechsel wurden bei 15, 30 und 60 simulierten Bildern pro Sekunde geprüft. M01 bis M27 mit Turniersieg und Platzierung sowie N03 wurden erneut durchgespielt. Der Vergleich auf physischen Geräten und mit den endgültigen Modellen steht aus.
