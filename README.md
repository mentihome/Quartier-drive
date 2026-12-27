# Quartier Drive
Originales mobiles Open-World-Spiel in Bärau, Schweiz. Godot 4.8 / GDScript, Querformat, offline. Gemeinsame Spielbasis 0.4.0 für NEIGHBORS 0.5.0 · siehe #5 und #6.

## Start
- Godot 4.8 öffnen, game/project.godot importieren und F6/F5 (Hauptszene: world/main.tscn).
- Desktop: WASD + rechte Maustaste zum Kameradrehen. Touch: links ziehen für Bewegung, rechts ziehen für Kamera.
- Ohne Internet spielbar. Aktuelle Karte: reales 500 × 500 m Gelände mit vereinfachten Strassen und Gebäudegrundrissen. Sechs spielbare Rollen, sechs Kinder-NPCs, einfache Modelle. M01–M03 am Baum starten. M04–M27 sind vereinfachte Abläufe, N03 ist als Meldevariante vorhanden. E Aktion, F ablegen, J Aufträge. Lokale Profildaten und Musik bleiben optional.
- Tests: python -m unittest discover -s tests -v
- Headless: godot --headless --path game --editor --import --quit; godot --headless --path game --quit-after 120

## Android
Workflow .github/workflows/android.yml baut eine ARM64-Debug-APK auf main, Pull Requests und manuell. Nach erfolgreichem Build: GitHub Actions → Lauf → Artifacts → quartier-drive-android-debug → ZIP entpacken, APK auf Android installieren. Debug-Schlüssel wird pro CI-Lauf ggf. neu erzeugt: bei Signaturwechsel alte Test-App deinstallieren (Speicherstände gehen verloren). Stabile Signatur vor längerem Test einrichten. Release-AAB später mit eigener Release-Signatur, nie Schlüssel in Git. Workflow muss auf GitHub erstmals ausgeführt und auf einem Gerät überprüft werden.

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

## Gemeinsame Entwicklung
Arbeite in diesem Checkout unter game/. Basis und Aufgaben stehen in Issue #5. Änderungen in eigenen Branches per Pull Request gegen integration/0.5.0 einreichen. Keine persönlichen Daten, privaten Modelle oder Spielstände einchecken.

Nach dem Godot-Import unter Linux mit separatem Testprofil ausführen:

```sh
for t in smoke recovery route summer; do
  XDG_DATA_HOME=$(mktemp -d) timeout 30 godot --headless --path game --fixed-fps 60 -s tests/$t.gd || exit 1
done
```

route prüft die Bewegung zum Baum und zur Garage. summer setzt die Figur an Ziele und simuliert Timing und Tore. recovery prüft Touch-Ereignisse, Migration und Sicherungen. Ein echter Gerätetest bleibt separat.
