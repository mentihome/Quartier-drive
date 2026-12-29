# M06 · Abwehr am Schuh

[Zeitlupe mit beiden Durchläufen](zeitlupe.mp4) · [Training](../../../game/tests/training.gd) · [Kontaktprüfung](../../../game/tests/keeper_contact.gd)

| 17bc6a6 | Korrektur |
| --- | --- |
| ![Ball dreht vor dem Rücken des Torwarts um](vorher.jpg) | ![Beide Fussspitzen weisen ins Feld, der Ball erreicht den Schuh](nachher.jpg) |

Beim zentralen Schuss stand der Torwart anfangs mit Blick ins Netz. Die alte Abwehr löste innerhalb eines Radius von 74 cm aus und schob den Ball zusätzlich 21 cm vor. Nun schaut der Torwart ins Feld. Für einen flachen Schuss prüft die Simulation beide Fussspitzen entlang des Weges zwischen zwei Physikschritten. Auch die Bewegung des Torwarts geht in diese Rechnung ein. Der Ball kehrt am ersten Kontaktpunkt um.

| Physikschritte/s | Abstand beim Abpraller vorher | Abstand nachher |
| ---: | ---: | ---: |
| 15 | 508 mm | −1,09 mm |
| 30 | 539 mm | +0,21 mm |
| 60 | 555 mm | +0,97 mm |

Gemessen vom nächsten animierten Schuhvertex zur Balloberfläche im ersten Bild mit positiver Rücklaufgeschwindigkeit. Ein negativer Wert bedeutet eine leichte Durchdringung. Die Werte gelten für den zentralen Schuss aus dem Anstoss im Heimderby. Das Spiel verwendet zwei angenäherte Kontaktflächen. Seitliche Hechtsprünge, individuelle Abwehrposen und die angekündigten Modelle sind offen.

## Nachstellen

```sh
for hz in 15 30 60
do
  XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --fixed-fps "$hz" \
    -s tests/keeper_contact.gd --quit-after 320 -- "$hz"
done
```

Der Test verwendet das M06-Testprofil, läuft 0,8 Sekunden vorwärts und löst einen normalen Schuss aus. Keine Änderungen an Ball, Spielstandsanzeige oder Torwartposition. Zwei zusätzliche Rechenproben prüfen freie Bahnen links und rechts sowie eine vollständige Durchquerung in einem Schritt.

Für die Bilder liefen die Windows-Spieldaten von 17bc6a6 und anschliessend das korrigierte Projekt in Godot 4.8 unter Linux mit GL Compatibility, Stufe 0. Die seitliche Prüfkamera stand relativ zur Feldmitte bei (2,48 / 1,09 / −8,38) mit Blick auf (0 / 0,73 / −9,54) und 37° Sichtfeld. Die Spielkamera bleibt unverändert. 960 × 540 je Seite. Die Zeitlupe zeigt 30 simulierte Bilder/s bei 6 Bildern/s. Beide Aufnahmen beginnen bei der ersten Position jenseits von −6,4 m. Links bleibt das letzte Bild für drei Bilder stehen. Die Standbilder zeigen jeweils den Moment der Umkehr.

Lokal bestanden beide M01–M27-Wege bis N03, das Training mit Parade und Eckschüssen, M06 mit Übergabe zu M07, der Flügeltest mit zwei Pässen und drei Toren, das Turnier mit vier Ladevorgängen, der Schussanlauf sowie 18 Abschlüsse mit sechs Rollen. Die Tests sind automatisiert. Der vorausgehende [Plattformlauf](https://github.com/mentihome/Quartier-drive/actions/runs/52559110980) und [Kameralauf](https://github.com/mentihome/Quartier-drive/actions/runs/52559111084) gelten für 17bc6a6 vor dieser Korrektur.
