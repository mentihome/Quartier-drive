# NEIGBOURS FC – United by the Fence
Originales mobiles Open-World-Spiel in Bärau, Schweiz. Godot 4.8 / GDScript, Querformat, offline. Version 0.1.0 Entwicklungsprototyp.

## Spielvision
Das verbindliche Spielkonzept und der neue Codex-Auftrag stehen in [NEIGBOURS-FC-GAME-DESIGN.md](docs/NEIGBOURS-FC-GAME-DESIGN.md). Das Repository behält seinen technischen Namen Quartier-drive.

## Start
- Godot 4.8 öffnen, game/project.godot importieren und F6/F5 (Hauptszene: world/main.tscn).
- Desktop: WASD + rechte Maustaste zum Kameradrehen. Touch: links ziehen für Bewegung, rechts ziehen für Kamera.
- Ohne Internet spielbar. Aktuelle Karte: reales 500 × 500 m Gelände mit vereinfachten Strassen und Gebäudegrundrissen. Noch keine Fahrzeuge, NPCs, Missionen oder fertigen Figuren.
- Tests: python -m unittest discover -s tests -v
- Headless: godot --headless --path game --editor --import --quit; godot --headless --path game --quit-after 120

## Android
Workflow .github/workflows/android.yml baut eine ARM64-Debug-APK auf main, Pull Requests und manuell. Nach erfolgreichem Build: GitHub Actions → Lauf → Artifacts → quartier-drive-android-debug → ZIP entpacken, APK auf Android installieren. Debug-Schlüssel wird pro CI-Lauf ggf. neu erzeugt: bei Signaturwechsel alte Test-App deinstallieren (Speicherstände gehen verloren). Stabile Signatur vor längerem Test einrichten. Release-AAB später mit eigener Release-Signatur, nie Schlüssel in Git. Der erste GitHub-APK-Build war erfolgreich. Ein Smartphone-Gerätetest steht noch aus.

## Projektstruktur
- game/ – Godot Projekt, Hauptszene, Spieler, Kamera und Karte
- tools/ – Geodaten-Konverter (OSM und swissALTI3D)
- docs/ – Codex-Auftrag und Geodaten-Quellen
- tests/ – Kartenvalidierung
- .github/workflows/ – geplanter automatisierter APK-Build
- AGENTS.md – Regeln für Codex
- data/raw/ – nur lokal (nicht in Git)

## Daten
© OpenStreetMap contributors (ODbL 1.0) – https://www.openstreetmap.org/copyright
© swisstopo – swissALTI3D.
Siehe docs/GEODATEN.md. Keine fremden Spielassets.
