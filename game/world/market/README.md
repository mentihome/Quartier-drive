# Asset-Registry · Apfelgarten und Markt

Alle Längen in Metern. Die gemeinsame Szene bleibt `res://world/main.tscn`. Über `world.detail.market.anchors[id].global_transform` lassen sich die Marker nach dem Aufbau ohne Szenensuche auflösen. Die Schlüssel sind unabhängig von privaten Namen, Rollen und der Reihenfolge der Kartendaten. Die Aufteilung in acht Gartenplätze folgt den beiden Haushälften an vier Standorten. Für die Besitzprüfung verbindet #8 die Schlüssel mit den autorisierten Haushalten.

| Schlüssel | Funktion |
| --- | --- |
| `garden/{id}` | Stammfuss, IDs 01a, 01b, 02a, 02b, 03a, 03b, 04a, 04b. a liegt strassenseitig. |
| `garden/{id}/approach` | Standpunkt für die mittleren Früchte, Blick zum Baum. Für die äusseren Äste zur jeweiligen Frucht gehen. |
| `garden/{id}/pick/{0…17}` | Mittelpunkt einer Frucht, aus den Blender-Zweigenden abgeleitet. Jeder Baum hat 18 einzeln schaltbare Punkte. |
| `garden/{id}/basket`, `…/ground` | Bewegliches Korbmodell beziehungsweise dessen fester Ausgangspunkt. Ursprung mittig unter dem Korb. |
| `garden/{id}/left`, `…/right` | Griffziele am bewegten Korb, entsprechend der Rig-Konvention .L bei +0,225 und .R bei −0,225 auf der lokalen X-Achse. Höhe 0,290. Korb mit Rand ungefähr 0,52 × 0,30 × 0,39 m. |
| `market/apple/table` | Absetzpunkt für den Korbboden. Drehung market.SIDE. |
| `market/{apple,ice,wash}/{arrival,wait,order,exit,departure}` | Getrennte, geordnete Kundenwege westlich der Fahrbahn. Die Autowäsche nimmt die Bestellung hier entgegen. Der Fahrzeugplatz liegt gegenüber. |
| `market/ice/home`, `market/ice/dock` | Standorte desselben Glacewagens. `dock_cart(true)` versetzt Wagen, Fahrgestell, Beschriftung und Licht, `false` stellt ihn zurück. Nur an freiem Ziel umstellen. Die normale Story startet am Haus. |
| `market/wash/car`, `…/tool`, `…/wand` | Vorhandenes Fahrzeug, Werkzeugzugang und Griff des Sprührohrs. |

## Schnittstellen

- #8 ruft nach einer gültigen Zustandsänderung `set_fruit("01a", 2, "picked")` oder `"growing"` bzw. `"ripe"` sowie `fill("01a", anzahl)` mit 0 bis 18 Früchten auf. Nachwachsende Früchte erreichen 42 % des reifen Modells. Der Aufrufer führt Bestand, Berechtigung, Tageszeit, Käufe und Save-Daten. Die visuellen Zustände werden beim erneuten Szenenaufbau initialisiert.
- #9 kann die Weltpositionen der beiden Griffmarker direkt an die vorhandenen Handziele übergeben. Der abgesonderte Probelauf in `practice.gd` führt sechs Handbewegungen aus, verwendet das bestehende Bewegungs- und Greifsystem und gibt den Griff beim Abstellen frei. Die Körperbewegung braucht noch eine Abnahme für jede Figur. Es gibt keine neue Animationsbibliothek.
- Der Probemodus ist auf `--tour-play --market-zone` begrenzt. Nach einem abgebrochenen Griff bleibt die Frucht reif. Es entstehen keine Buchungen oder dauerhaften Zustände. Weder Besitz noch Verkaufsberechtigung werden aus privaten Angaben abgeleitet.

## Herkunft und Wiederaufbau

`blender -b -t 2 -P tools/model_market.py` im Projektstamm schreibt `Harvest.glb`. Danach mit Godot 4.8 importieren. Alle neuen Meshes und das Kontaktgeräusch stammen aus den mitgelieferten Skripten.

| Meshes in Harvest.glb | Aufbau und verwendete Projektmaterialien |
| --- | --- |
| Trunk0/1, Sprays0/1, Spur0_0 bis Spur1_17 | Zwei eigene Baumformen, UV-Rinde mit Normalen und Rauheit, windbewegte Blattsprays, 36 Zweigmarker. Rinden- und Blattkarten aus [EZ Tree unter MIT](../oak/SOURCES.md), [Lizenz](../oak/EZ-Tree-LICENSE.txt). Das Blattmotiv stammt von einer Eiche. |
| Apple, Stem, Leaf | Ausgeformte Stielmulde und kelchseitige Rippen, Stiel und Blatt. Eigener Shader fruit.gdshader und vorhandene Feinstruktur lime.png. |
| Willow, Crate, Joinery | Geflochtene Weide, formgebende Griffe, Latten, Tragleisten und abgeschrägte Holzkanten. Vorhandene eigene Holzoberflächen aus tools/cedar_maps.py und tools/world_surfaces.py. |
| Canvas, Stripe, Alloy, Hose, Pail | Gestreifte Markise mit gewellter Kante, Metallgestell, Schlauchtrommel, Düse und Eimer. Vorhandene Struktur- und Rauheitskarten. |
| Externe Projektressourcen | Glacewagen aus dem bestehenden Fete.glb, [Fahrzeuge aus Valley.glb](../../../docs/review/estate/README.md) mit Materialien aus arrival.gd und Pflaster aus [den vorhandenen Steinkarten](../stone/). Keine privaten Fotos oder zusätzlichen Kaufassets. |

Die Szeneninstanzen teilen die importierten Meshes. Automatische Mesh-LODs sind im GLB-Import aktiviert. Der bestehende Kit-Batcher fasst Bäume und Marktobjekte zusammen. Separate MultiMeshes schalten Baumfrüchte und Korbinhalt je Haushalt. Blatt und Stiel enden bei 12 m, Korb bei 24 m und Früchte bei 28 m.
