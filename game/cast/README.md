# Fiktive Spielfiguren

Die 15 kompilierten Godot-Ressourcen stammen aus den öffentlichen Testprofilen in `tools/characters`. Sie enthalten ein generiertes Rig mit Bewegungen, Kleidung und Texturen. Als Laufzeitdaten werden nur Mobilität, Spielbarkeit und die zwei Schrittlängen übernommen. Sechs Erwachsene sind steuerbar. Sechs Kinder bleiben NPCs. Drei Gäste dienen dem Fussball und der Erzählung und gehören nicht zur Figurenauswahl.

Die Geometrie basiert auf den [CC0-Assets von MakeHuman](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md). Für den Neuaufbau Blender 4.3.2, Godot 4.8 und den MakeHuman-Checkout a8bc2d54 verwenden. Das Skript benötigt einen bisher nicht vorhandenen Ausgabeordner.

```sh
python3 tools/characters/fixture_cast.py /path/to/makehuman /path/to/new-build --full --bundle
sha256sum --check tools/characters/cast.sha256
```

Der Neuaufbau ersetzt die generischen Ressourcen und aktualisiert die Prüfliste. Nur das generierte Verzeichnis verwenden. Private Zuordnungen bleiben in der lokalen Werkstatt und haben beim Laden der eigenen Figuren Vorrang. Die Prüfliste gehört zum jeweiligen Build. Der Schalter `-- --fallback` erlaubt den Gegenvergleich mit den vereinfachten Ersatzfiguren.
