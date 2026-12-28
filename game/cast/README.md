# Fiktive Spielfiguren

Die 15 kompilierten Godot-Ressourcen stammen aus den öffentlichen Testprofilen in `tools/characters`. Sie enthalten ein generiertes Rig mit Bewegungen, Kleidung und Texturen. Als Laufzeitdaten werden nur Mobilität, Spielbarkeit und die zwei Schrittlängen übernommen. Sechs Erwachsene sind steuerbar. Sechs Kinder bleiben NPCs. Drei Gäste dienen dem Fussball und der Erzählung und gehören nicht zur Figurenauswahl.

Beim spielbaren `adult0` stammt der angepasste Kopf aus [Microsoft Rocketbox](../../tools/characters/pilot/README.md). Die [MIT-Lizenz](../../tools/characters/pilot/LICENSE-Rocketbox.md) liegt der Ressource als Metadatum `license` bei. Die übrige Geometrie basiert auf den [CC0-Assets von MakeHuman](https://github.com/makehumancommunity/makehuman/blob/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/LICENSE.ASSETS.md). Für den Neuaufbau Blender 4.3.2, Godot 4.8 und den MakeHuman-Checkout a8bc2d54 verwenden. Das Skript benötigt einen bisher nicht vorhandenen Ausgabeordner.

```sh
python3 tools/characters/fixture_cast.py /path/to/makehuman /path/to/new-build --full --paired-assets /path/to/rocketbox --bundle
sha256sum --check tools/characters/cast.sha256
```

Für eine einzelne Aktualisierung von `adult0` den Schalter `--full` weglassen. Ohne `--paired-assets` erzeugt der frühere Vollaufbau weiterhin die generische Vergleichsfigur ohne Augenpaar. Der Pilotentest verlangt die neue Ressource. Siehe [Aufnahme und Prüfbericht](../../docs/characters/review/dialogue.md).

Der Neuaufbau ersetzt die generischen Ressourcen und aktualisiert die Prüfliste. Nur das generierte Verzeichnis verwenden. Private Zuordnungen bleiben in der lokalen Werkstatt und haben beim Laden der eigenen Figuren Vorrang. Die Prüfliste gehört zum jeweiligen Build. Der Schalter `-- --fallback` erlaubt den Gegenvergleich mit den vereinfachten Ersatzfiguren.

Seit dem Abgleich mit #19 (e18acb2) speichert `bundle_public.gd` für jede Rolle eine komprimierte Godot-`PackedScene`. Mesh und Animationsdaten werden geteilt, während eine Instanz lebt. Skelett, AnimationPlayer, Griff, Blick und Trikot bleiben pro Instanz getrennt. Bei vollständig konstanten, linear oder stufig interpolierten Transformationsspuren bleibt genau ein Schlüssel erhalten. Er setzt die Pose beim Clipwechsel zurück. Die bewegten Spuren behalten Zeiten und Werte. Das alte öffentliche Format und die lokalen GLB-Profile lassen sich weiter laden.

Mit leerem Testprofil prüft `public_cast.gd` die Profilfelder, getrennte Instanzen, Auswahl, Filmstart, Matchwechsel und Rückkehr. `characters.gd` prüft zusätzlich Rollen, Rollstuhl, Griff und Spielstand.
