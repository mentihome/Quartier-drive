# M15 im niedrigen Grafikprofil

[Zum Film mit beiden Spielständen](vergleich.mp4) · [Messwerte aller 180 Bilder](vergleich.csv)

![Blick von der Bühne über den Festplatz, bisherige und verringerte Geometrie](buehne.jpg)

## Was sich im Spiel ändert

Nur bei kleinen, entfernten Nebenfiguren wechselt Godot in Profil 0 das Körpernetz. Der Wechsel berücksichtigt Kameratiefe, Bildhöhe und Blickwinkel. Zwei Schwellwerte verhindern ständiges Umschalten am Übergang. Das Rig läuft durch. Augen, Haare, Schuhe, Hilfsmittel und die übrigen separaten Teile behalten ihre Geometrie. Die gesteuerte Figur, der Kader auf dem Feld, die Filmkamera, inszenierte Personen, Gesprächsfenster und die höheren Grafikprofile verwenden die ursprünglichen Netze.

## Vergleich im laufenden Godot 4.8

Links läuft 03440ab, rechts die Änderung für die Fernansichten vor dem Vorladen beim Start. Derselbe automatisierte Weg in M15 führt zur grossen Bühne mit Band. Aufnahmen aus dem gemeinsamen Projekt mit öffentlichen Testfiguren, GL Compatibility und Mesa llvmpipe unter Linux, je 1152 × 648, 30 feste Schritte pro Sekunde, ohne Ton. Dem Video wurden Überschriften hinzugefügt. Die CSV enthält Godots Zähler am Ende jedes Bilds.

| Bild | Renderprimitive bisher | Mit Fernansichten | Zeichenaufrufe je Seite |
|---|---:|---:|---:|
| 0 · vor der Rampe | 423 715 | 396 204 | 416 |
| 68 · Aufstieg | 347 088 | 347 088 | 366 |
| 164 · Schwenk | 536 749 | 481 673 | 431 |
| 179 · Blick ins Quartier | 612 017 | 529 421 | 452 |

In 74 von 180 Bildern sinkt die Zahl der Primitive. Insgesamt werden 64 057 041 statt 67 167 305 gezeichnet, 4,63 % weniger. Spielerpositionen, gemeldete Tiefen der sichtbaren Figuren und Zeichenaufrufe stimmen in jedem Paar überein. Der Film hat eine feste Zeitachse. Reale Bildraten, Speicherlast beim Laden und sichtbare Übergänge auf Android-Hardware sind gesondert zu prüfen. Der zusätzliche Platzbedarf für sieben Ressourcen im Projekt liegt bei rund 1,8 MiB.

## Nachstellen

Aus dem Repository-Stamm mit dem aktuellen Aufnahmeskript und je einem leeren Testprofil und Bildordner. Für die vorige Revision dasselbe externe Skript und denselben Grafiktreiber verwenden.

```bash
WALK_SHOTS="$(mktemp -d)"
export WALK_SHOTS
XDG_DATA_HOME="$(mktemp -d)" godot --path game --resolution 1152x648 --disable-vsync \
  --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 30 \
  -s "$PWD/tools/festival_ramp.gd" --quit-after 410
```

## Änderungen aus dem Figurenbau

Die Originale in `game/cast/` bleiben unverändert. Lokale Atelier- und Privatmodelle nehmen diesen Pfad nie. Die abgeleiteten Netze in `game/world/crowd/` gelten nur für die passende SHA-256-Prüfsumme des öffentlichen PackedScene-Assets. Für den Pilot gelten weiterhin die im Modell enthaltenen [Lizenzhinweise](../../../tools/characters/pilot/LICENSE-Rocketbox.md). Bei einem Austausch fällt das Spiel auf das neue Original zurück. Die Fernansichten erst nach Sichtprüfung der neuen öffentlichen Modelle mit Godot 4.8 neu erzeugen und testen.

```bash
sha256sum --check tools/characters/cast.sha256
godot --headless --path game -s "$PWD/tools/characters/bake_distance.gd"
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path game --fixed-fps 30 \
  -s tests/crowd_detail.gd --quit-after 400
```

Der Test erwartet sieben kompatible Figuren. Er prüft auch eine veraltete Prüfsumme, gültige Hautgewichte und Indizes, Material, Zoom, Inszenierung, Menü, Spielerkader und Figurenwechsel. Bei neuen Mesh-Namen oder Rigs den Test und die Auswahl der Netze erneut mit #9 abstimmen.
