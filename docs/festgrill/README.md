# Grill beim Festplatz · #10

Gleicher Spielstand in M11, 19 Uhr. Vergleich mit 7aa5ce8 aus #25. Godot 4.8 Stable, GL Compatibility auf Hoch unter Linux mit Mesa llvmpipe, 1280 × 720. Die Bilder sind unbeschnittene WebP-Kopien aus dem Spiel. Für die drei festen Kameras sind HUD und Missionsbeschriftungen ausgeblendet.

| Blick | Vorher | Nachher |
|---|---|---|
| Rost | ![Alt](Before-rim.webp) | ![Neu](After-rim.webp) |
| Standfüsse | ![Alt](Before-stand.webp) | ![Neu](After-stand.webp) |
| Eiche | ![Alt](Before-oak.webp) | ![Neu](After-oak.webp) |

## Spielkamera während M11

![M11 nach dem Auflegen der drei Spiesse, kleines Grafikprofil](M11.webp)

Die bestehende M11-Sequenz in `game/tests/grill_reel.gd` läuft mit automatisierten Eingaben. Das Bild stammt aus dem ersten dargestellten Frame nach dem Auflegen aller drei Spiesse. Für eine ganze Sequenz die Umgebungsvariable `NEIGHBORS_FRAMES` auf ein leeres absolutes Ausgabeverzeichnis setzen und den Test mit Grafik starten.

## Umsetzung und Prüfung

Eigenes Blender-Modell mit emaillierter Schale, Einfassung, Lüftung, Holzgriffen und Aufnahmen für die geländeabhängigen Beine. Godot erzeugt die Detailstufen beim Import. Der gemeinsame Rost bündelt 13 Stäbe in einem MultiMesh. Beim Start des Festmenüs übernehmen die interaktiven Spiesse. Nach Abbruch oder Abschluss erscheint wieder die normale Platzansicht.

```sh
# Optional den mitgelieferten Export mit Blender 4.3.2 erneuern
blender -b --factory-startup -P tools/model_kettle.py
godot --headless --path game --editor --import --quit
GRILL_VIEWS=$(mktemp -d)
export GRILL_VIEWS
XDG_DATA_HOME=$(mktemp -d) godot --path game --fixed-fps 15 --audio-driver Dummy --disable-vsync --resolution 1280x720 -s "$PWD/tools/kettle_views.gd"
```

Lokal geprüfte Fälle umfassen alle vier Menüverläufe, Abbruch mit unverändertem Kontostand und Spielstand, Touch-Eingaben, Buchung und Übergang zu M12. Die einfache Projektorform, die helle Leinwand und die flächige Rückseite im Blick zur Eiche fallen noch deutlich auf. Nächster Schritt ist die Überarbeitung der Projektionsanlage und ihrer Beleuchtung. Keine Abnahme der Gesamtgrafik oder der Laufzeit auf Zielhardware.
