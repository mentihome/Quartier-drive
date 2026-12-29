# Waschplatz · Fahrzeug und Sprühflächen

[Spielaufnahme mit Ton](Waschfahrt.mp4) · [Bauauftrag #10](https://github.com/mentihome/Quartier-drive/issues/10#issuecomment-8170070114) · Code b8c115b auf Basis von #21 (b43ebff)

Die Aufnahme zeigt die Anfahrt, den Weg zur Lanze und die Reinigung. Nach acht von sechzehn Feldern startet das Spiel mit dem gespeicherten Zwischenstand neu. Der Spielton ist um 15 dB angehoben. Am Schnitt entfallen die leeren Bilder beim Beenden. Der Ablauf wird über den vorhandenen Godot-Spieltest gesteuert. Die Kamera am Waschplatz gehört zur Spielmechanik.

| Szene | Vorher | Nachher |
|---|---|---|
| Garage, gleicher Blick auf b43ebff und b8c115b | ![Garage bisher](Vorher.webp) | ![Garage jetzt](Nachher.webp) |
| Einfahrt, bisherige Spielaufnahmen aus bc3f35c | ![Kurve bisher](../wash-050/Kurve-bc3f35c.jpg) | ![Kurve jetzt](Kurve.jpg) |
| Sprühen | ![Sprühen bisher](../wash-050/Waschstrahl-bc3f35c.jpg) | ![Sprühen jetzt](Waschstrahl.jpg) |
| Gereinigt | ![Sauber bisher](../wash-050/Sauber-bc3f35c.jpg) | ![Sauber jetzt](Sauber.jpg) |
| Weitere Ansichten | ![Heck](Heck.webp) | ![Blauer Wagen](Blau.webp) |
| Forward+ Stufe 2 und Compatibility Stufe 0 | ![Forward+](Forward.webp) | ![Mobilprofil](Mobil.webp) |

## Modell und Übergabe

Der [Blender-Generator](../../../tools/model_estate.py) und Valley.glb sind Eigenarbeit für dieses Projekt unter den bisherigen Projektbedingungen. Die Gummistruktur verwendet die vorhandene Kieskarte aus world/summer. Keine externen Modelle, Marken, echten Nummernschilder oder Fototexturen aus privaten Vorlagen. Neubau mit Blender 4.3.2 aus dem Projektstamm und anschliessendem Import in Godot 4.8.

```sh
blender -b -t 2 -P tools/model_estate.py
godot --headless --path game --import
godot --headless --path game --fixed-fps 30 -s tests/estate.gd --quit-after 120
```

- 897 008 Byte GLB, 783 597 Byte importierte Szene im Test. 26 096 Dreiecke pro Wagen vor LOD, davon 2 444 auf zehn waschbaren Lack- und Glasflächen. Automatische Import-LODs und distanzabhängige Kleinteile.
- #8 behält die bisherige Fahrkurve, Kollision, vier Radnaben mit 0,34 m Radius, Schmutzbits und Auszahlung. Die Trefferprüfung nutzt einen lokalen Dreiecksindex. Bei weiteren Karosserieänderungen die 16 Trefferfelder und die Maske in silt.gdshader zusammen prüfen.
- #9 findet unter car.kit die Drehpunkte DoorFrontL, DoorFrontR, DoorRearL und DoorRearR. Der Test schwenkt jede Gruppe einzeln. Im Spiel bleiben die Türen geschlossen. Vor einer Einstiegsanimation muss die Wäsche bei offenen Türen gesperrt oder der statische Trefferindex nachgeführt werden.

## Prüfung und Grenzen

Godot 4.8 unter Linux mit Mesa llvmpipe, 1280 × 720. [Kameraskript](../../../tools/forecourt_views.gd) mit CAR_VIEWS als absolutem Ausgabeordner und --fixed-fps 15. Vergleich bei identischer Kamera, Tageszeit und Profilstufe in Compatibility für die gesamte Garagenansicht bay.

| Stufe | Zeichenaufrufe vorher → jetzt | Primitive vorher → jetzt |
|---|---:|---:|
| 2 | 447 → 489 | 561 923 → 594 907 |
| 0 | 218 → 240 | 103 113 → 125 129 |

Die aufwendigere Geometrie kostet zusätzliche Zeichenaufrufe. Als Nächstes gleichartige Zierteile und Radmaterialien zusammenfassen und auf einem Android-Gerät messen. Das Mobilprofil am PC belegt weder die Bildrate noch die Speichergrenze auf dem Handy. Im Nahbild bleiben die Seitenscheiben sehr dunkel und die Schmutzränder wirken stellenweise zu scharf.

- 384 Strahlen gegen die Fahrzeugseite erreichten alle 16 Zonen. Der vollständige Dreieckstest und der Index lieferten identische Treffer innerhalb 0,1 mm einschliesslich übereinstimmender Fehlschüsse. Ein isolierter Durchlauf benötigte 201 616 bzw. 987 µs für den gesamten Satz. Diese Messung betrifft nur die Trefferabfrage.
- wash_traffic prüfte 501 Posen, Lenkung, Anhalten, Wiederanfahren, vier Zusammenstösse, zweite Garage und N03. wash_walk prüfte zwei Tage mit zwei Rollen, Neustart bei halber Wäsche und nach Auszahlung. Guthaben nach erneutem Laden 112, 112, 100, 100, 100, 100 QF.
- M01–M27 bestanden für Turniersieg und Platzierung, jeweils mit N03. Spielstandintegrität und Weltprüfungen bestanden.
- Für neue Bilder die isolierten Testverzeichnisse aus tools/check_game.sh verwenden. WASH_FRAMES auf einen absoluten Ausgabeordner setzen und für first und finish denselben temporären Spielstand verwenden. Für Einzelbilder mit 15 FPS [estate_shots.gd](../../../tools/estate_shots.gd) aufrufen. Für den Film tests/wash_walk.gd direkt mit --fixed-fps 12 und --write-movie je Phase ausführen. Die Aufnahmefrequenz ist fest vorgegeben.
