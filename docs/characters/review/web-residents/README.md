# Sechs Bewohner im ersten Kapitel

Prüfstand im gemeinsamen Godot-Projekt von #21 auf Basis von `3f2794e`. Die Aufnahmen zeigen die sechs öffentlichen, fiktiven Rollen. [Bau, lokaler Import, Webexport und Testbefehle](../../../../tools/characters/population/README.md)

## Godot 4.8 Desktop

Bisherige Besetzung und Versuch im selben Spielstand mit identischem Kameraskript. Für die Nahaufnahme hält das Skript die Simulation an, setzt die Ruhepose auf 0,28 Sekunden und richtet den Bildausschnitt an der Kopfhöhe aus. Die Portraits blenden die Oberfläche und nahe Passanten aus. Die Spielkamera zeigt beides. Für jede Messung wurde ein frisches Testprofil verwendet.

| Ausschnitt | Bisher | Versuch |
| --- | --- | --- |
| Figur 01 | ![Bisheriges Gesicht](face-previous.jpg) | ![Neues Gesicht](face-latest.jpg) |
| Spielkamera | ![Bisherige Besetzung](world-previous.jpg) | ![Neue Besetzung](world-latest.jpg) |

[Alle sechs Gesichter](Gesichter.jpg) · [Ganzkörper](Ganzkoerper.jpg) · [Spielszenen mit Bewegung](street.mp4)

Von oben links nach unten rechts sind eine junge Frau, ein Sportler, ein älterer Mann, eine ältere Frau, ein Handwerker und eine Geschäftsinhaberin zu sehen. In der Bewegung steuert das Testskript die Spielfigur über die Touch-Eingaben 11,46 Meter weit. Die Aufnahme enthält Gehen, Rennen und Auslaufen in M01. Godot Desktop mit Mesa llvmpipe, 768 × 432, 54 Bilder in 3,6 Sekunden bei fester Simulationsrate, ohne Ton. Das Wiedergabetempo ist unabhängig von der gemessenen Leistung.

## Chromium und WebGL 2

| Auswahl | Nach dem Gehen |
| --- | --- |
| ![Auswahl im Browser](menu.jpg) | ![Mission im Browser](move.jpg) |

[Messreihe](browser.json) aus Playwright bei 704 × 396 Pixeln. Bei gedrückter W-Taste erreichte der Browser über 20 aufeinanderfolgende Intervalle von requestAnimationFrame **0,43 Bilder/s**. Das 95. Perzentil lag bei **3021 ms**. Gemessen wurde die Browserfrequenz des ganzen Spiels mit SwiftShader. Es war kein WebGPU-Adapter verfügbar. Der Webexport umfasst 66 285 972 Byte Spieldaten plus Laufzeit.

**Der Webtest bleibt rot.** Die 28 Konsoleneinträge umfassen 14 Meldungen `Parameter "fd" is null` und die zugehörigen Aufruforte in `_font_is_multichannel_signed_distance_field`. Auswahl, Start und Bewegung liefen durch. Für PC mit Grafikkarte und Android fehlen noch Messungen und eine Freigabe.

## Technische Kontrolle

- 31 Python-Tests, Import, Start, Auswahl aller sechs Rollen, Test der Spielstände und Szenenwechsel bestanden. Nachtwache bis N03 und einmalige Gutschrift von 45 Quartierfranken nach Rollenwechsel geprüft.
- 18 Szenen mit derselben Folge von 60 Knochen und 21 Clips. 378 Kombinationen im Animationstest. Der Test prüft unter anderem gültige Transformationen. Die künstlerische Beurteilung bleibt separat.
- Hohe Stufe mit 45 748 bis 56 850 Dreiecken, mittlere mit 10 328 bis 13 230, niedrige mit 7 960 bis 9 769, einschliesslich ausgeblendeter Requisiten. Im Web sind die beiden kleineren Stufen enthalten.
- An der Grillzange wurden pro Figur und Stufe 85 Posen abgetastet. Der Abstand des nächsten Hautpunkts zur Griffachse lag zwischen 8,51 und 13,43 mm. Die Sohlen liegen bei der geprüften Ruhepose maximal 2,42 mm von der lokalen Nullebene entfernt. Die Prüfung deckt weder alle Kollisionen noch das Rutschen auf Treppen ab.
- Meshoptimizer vereinfacht die Geometrie offline mit geschützten Kontaktpunkten. Der Versuch mit Meshopt-komprimiertem GLB scheiterte im Godot-Lader. Das Muster mit KTX2 allein liess sich mit 21 Animationen öffnen. Die geprüften Spielressourcen verwenden Godot-Szenen mit komprimierten Texturen und Mipmaps.
- Frisuren, Bart und Falten wirken aus der Nähe teilweise flächig. Die ältere Frau braucht stärkere Altersmerkmale. Die vorhandenen Bewegungen und der Blickkontakt brauchen weitere Sichtprüfungen im Dialog. Kinder und Besucher behalten ihre bisherigen Modelle.

Figuren aus [Microsoft Rocketbox](../../../../tools/characters/pilot/LICENSE-Rocketbox.md) und dem öffentlichen MakeHuman-Testrig. Kartengrundlagen © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) und © swisstopo. Keine privaten Bildquellen, persönlichen Daten, Spielstände oder Modelldateien in diesem Nachweis.
