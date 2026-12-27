# Entwicklungsauftrag: Quartier Drive – Bärau

## Ziel
Eigenständiges Android-Open-World-Spiel mit frei begehbarem, realitätsnahen Schweizer Quartier (500 × 500 m), inspiriert vom Genre des urbanen Sandbox-Spiels. Keine Kopie bestehender Spiele. Offline, Querformat, Touch, Deutsch. Arbeitsname Quartier Drive, Paketname ch.mentihome.quartierdrive (vor Veröffentlichung prüfen).

## Ausgangslage
Godot 4.8 / GDScript. Die erste Welt ist aus öffentlichen OSM-Geometrien und swissALTI3D-Gelände zusammengefügt. Grundrisse und Strassen real, Gebäudehöhen teilweise geschätzt, Fassaden und Dächer noch generisch. Der aktuelle Spieler ist eine Platzhalter-Kapsel. Die Karte nutzt LV95 und einen lokalen Ursprung; x Ost, z Süd, y Höhe relativ zum Mittelpunkt.

## Meilensteine
1. **0.1 – Erkundung** (Grundgerüst vorhanden): originaler Low-poly Avatar mit Animationen, echte Touch-Joysticks, Kamera mit Kollisionsvermeidung, Sprint, Pausenmenü, Respawn, saubere Geländekollision, Strassenkreuzungen, einfacher Kompass. Akzeptanz: 10 Minuten frei gehen, keine Abstürze, kein Fallen durch die Welt, Bedienung am echten Handy.
2. **0.2 – Fahren**: zwei eigene Fahrzeuge, Ein-/Aussteigen, Follow-Kamera, Arcade-Lenkung, Bremse/Rückwärts, einfache Federung, Hinderniskollision, Reset. Akzeptanz: vollständiger Rundkurs ohne Softlock; Touch funktioniert parallel.
3. **0.3 – Quartier verfeinern**: echte Dächer wenn lizenzierte swissBUILDINGS3D-Daten verfügbar, Fassadenstile, Vegetation, Strassenmarkierungen, Beleuchtung; Gebäude/Strassen an Gelände anpassen, Brücken und Wege prüfen. Keine personenbezogenen Schilder oder Innenräume erfinden.
4. **0.4 – Leben**: einfache NPCs und KI-Verkehr über Strassengraph; Fussgängerwege separat; Tag/Nacht, originale Geräusche, Liefer- und Erkundungsmissionen.
5. **1.0 – Stabilität**: Menü, Speicherstände, Einstellungen, Tutorial, Qualitätsstufen, Accessibility, App-Icon, Android Release/AAB und Datenschutzhinweise. Separate Freigabe für Veröffentlichung.

## Technische Anforderungen
- Godot GL Compatibility, ARM64, Android Querformat; Ziel 30 FPS stabil auf mittlerem Android-Gerät, 60 FPS optional. Zielbudget <200 MB APK und <500 MB RAM, nur Zielwerte bis gemessen.
- Statische Welt in Chunks gruppieren; Mesh-/Material-Batching, LOD, Instancing für Bäume, wenige Echtzeitlichter. CPU/GPU/Memory mit Profiler und mindestens zwei Android-Geräten messen.
- Geometrie-Import deterministisch, Quellen und Lizenz dokumentieren; keine Standortabfrage im Spiel.
- Desktop WASD und rechte Maustaste + Touch links Bewegung/rechts Kamera, Multitouch. Später echte Joystick-Anzeige und fahrbezogene Tasten.
- Keine externen Dienste erforderlich. Laufzeitfehler sichtbar; Save-Version und Migration. Keine realen Grundstücks-Innenbereiche oder privaten Daten ergänzen.
- Android APK debug über CI; Release-Signatur geheim halten, optional dauerhaften Testschlüssel separat als GitHub Secret konfigurieren.

## Definition of Done pro PR
Godot importiert ohne Parserfehler, Headless-Start erfolgreich; Python-Tests grün; bei Änderungen an Karte geometrische Grenzen und Spawn prüfen; Android APK exportiert, Signatur verifiziert, tatsächlich installiert und auf einem Smartphone getestet (Gerät/FPS/Fehler dokumentieren). APK als Actions-Artefakt, nicht im Git-Repo. README aktualisieren.

## Nächster Codex-Task
Beginne mit 0.1 und prüfe die bestehende Szene. Verbessere Darstellung der realen Karte (Gelände, Strassenübergänge, Gebäudekollisionen, Orientierung) und Touch-Steuerung. Implementiere den ersten originalen animierbaren Avatar und Respawn. Starte CI, repariere alle Buildfehler und liefere eine installierbare Debug-APK. Keine weiteren Versionen vor Abnahme der 0.1.
