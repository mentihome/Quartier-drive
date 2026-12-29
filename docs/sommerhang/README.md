# Gehweg, Wald und Quartiereingang · #10

Realer Render der gemeinsamen Godot-Hauptszene bei 119eeb3 im Vergleich zum vorigen Stand 36c5ead. Die Bilder verwenden jeweils dieselbe feste Kamera, 1280 × 720, 49° Sichtfeld, klares Wetter und Stufe Hoch. Der Test bereitet Schritt 20 mit kleiner Bühne vor und blendet die UI aus. Godot 4.8 Stable lief unter Linux mit GL Compatibility und Mesa llvmpipe.

| Standort | 36c5ead | 119eeb3 |
|---|---|---|
| Einfahrt 19 Uhr | ![vorher](../panorama/finalP-gate-1140.webp) | ![nachher](gate-1140.webp) |
| Garten | ![vorher](../panorama/finalP-garden-1140.webp) | ![nachher](garden-1140.webp) |
| Spielwiese | ![vorher](../panorama/finalP-picnic-1140.webp) | ![nachher](picnic-1140.webp) |
| Einfahrt 9.30 Uhr | ![vorher](../panorama/finalP-gate-570.webp) | ![nachher](gate-570.webp) |
| Einfahrt 21.20 Uhr | ![vorher](../panorama/finalP-gate-1280.webp) | ![nachher](gate-1280.webp) |

[29 Sekunden Gameplay aus M01 bei 19 Uhr](m01.mp4). Das Skript holt die Kiste in der Garage, geht ab der Ausfahrt ohne Sprint auf dem Weg zum Festbaum und legt dort die Kiste ab. Es verwendet Bewegungs- und Kameraeingaben mit zwölf synthetischen Testfiguren, ausgeblendeter UI und einer vorgewählten Missionsstufe. Der Clip ist von 800 × 450 auf 640 × 360 verkleinert. Keine privaten Profile, Fotos, Audio- oder Modelldateien.

## Prüfen

Die [Aufnahme-Anleitung](../panorama/README.md) gilt weiterhin. Für die Gehroute das synthetische Atelier im isolierten Profil einbinden und `-- walk cast evening stroll` verwenden. Für den Tag `evening` weglassen. Die 348 Frames bei festen 12 Bildern/s sind kein Leistungstest.

Die Strasse behält alle 989 geprüften Segmente ausserhalb des gesondert ausgestalteten Fusswegs. Die zusätzlichen Randsteine sind optisch. Die Schatten unter Pflanzen und Fahrzeugen verwenden eine statische Kontaktmaske. Der Wald ausserhalb des Kartenausschnitts ist prozedural. Bei 19 Uhr am Eingang meldet Godot 1’539 Zeichenaufrufe und 1’717’116 Primitive. Zum Vergleich waren es 1’496 und 1’437’727 vor dem Ausbau und 1’546 und 1’966’683 im ersten Probelauf bei geringerer Auflösung. Der Aufwand für Blätter und Fernsicht bleibt auf Geräten zu messen.

## Übergabe an #8

- 10 Python-Tests und 14 Godot-Skripte einschliesslich Import und Start lokal erfolgreich. Die neuen Prüfungen betreffen die drei Vegetationsmeshes und die Kontaktmaske. Eine Zwischenaufnahme meldete beim Beenden zwei verbliebene Ressourcen. Der vollständige letzte Bildlauf war frei von Skript- und Ressourcenfehlern.
- Eine lokale Merge-Prüfung mit #18 bei 9e7b463 ergab einen Konflikt in `weather.gd` bei Schattenstufen und Nebeldichte. `main.gd` liess sich textuell kombinieren. #8 entscheidet über das gemeinsame Profil und prüft erneut an denselben Standorten. Es wurde kein Merge vorgenommen.
- Der Standort der Spielwiese und die getrennte 3v3-Arena sind unverändert. Kein Nachweis der korrigierten Platzierung. Bestehende Gebäude auf der rechten Seite schränken den Blick weiterhin ein. Die Gebäudeformen bleiben angenähert. Der Netzwerkfilter blockierte den Abruf von Kachel 1168-32. Der amtliche Geometriepilot ist offen.
- Sichtbar bleiben wiederkehrende Fassaden, grobe Silhouetten und die vereinfachte Strassenverzweigung. Die visuelle Freigabe steht aus.

© OpenStreetMap contributors (ODbL) und © swisstopo für das Höhenmodell. [Quellen](../../game/world/DATA-LICENSE.md)
