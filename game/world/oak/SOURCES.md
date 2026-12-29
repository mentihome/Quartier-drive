# Festwiese · Material und Modellnachweis

* **Ground037** von ambientCG, [Original](https://ambientcg.com/view?id=Ground037), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Die beiden 1024²-Karten stammen unverändert aus [Terrain3D, Demo mit Lizenzdatei](https://github.com/TokisanGames/Terrain3D/tree/2d1bf6272afee3fc11f05051eb8289544d6cf922/project/demo/assets/textures). Albedo und Höhe sowie Normalen und Rauheit sind jeweils zusammengefasst. Die Wiese nutzt Farbe, XY-Relief und Rauheit. Das bisherige Material liefert die grossflächigen Farbwechsel.
* **EZ Tree 1.1.0**, Daniel Greenheck, [npm](https://www.npmjs.com/package/@dgreenheck/ez-tree/v/1.1.0), [MIT](EZ-Tree-LICENSE.txt). Aus dem Paket stammen das Profil oak_large, die drei oak_*_1k.jpg aus src/lib/assets/bark und oak_color.png aus src/lib/assets/leaves als leaves.png. Kein eingekauftes Modell. Für die zwei Varianten wurden Verzweigung und Belaubung angepasst, in Blender 4.3 die Krone über dem Weg angehoben, der Stammfuss verbreitert und UVs und Normalen übertragen. oak.glb und grove.glb enthalten Geometrie, Godot weist die Karten den MultiMeshes zu. Die beiden transparenten *_view.png wurden mit Cycles aus diesen Bäumen berechnet und sind nur für den Waldrand bestimmt.
* **Fensterladen** aus eigener Blender-Geometrie. Neu erzeugen mit `blender -b --factory-startup -P tools/make_shutter.py`. Die Glasflächen und das Licht bleiben dynamisch. Keine Übernahme privater Fotos.

## Eichen nachbauen

Im Projektstamm starten. Node 24, Blender 4.3.2 und die eingecheckten Texturen werden benötigt. Die Generierung ist für den Spielstart nicht erforderlich.

```sh
root="$PWD"
work=$(mktemp -d)
cp tools/trees/prepare.mjs "$work/"
cd "$work"
npm install --ignore-scripts @dgreenheck/ez-tree@1.1.0 three@0.188.0
node prepare.mjs
blender -b --factory-startup -P "$root/tools/trees/bake.py"
```

## Gartenränder

[Terrain3D-Demo](https://github.com/TokisanGames/Terrain3D/tree/2d1bf6272afee3fc11f05051eb8289544d6cf922/project/demo/assets), Modelle RockA, RockB und RockC, auf Meter normiert und neu gebündelt. [Rock023](https://ambientcg.com/view?id=Rock023) von ambientCG, CC0 1.0, Texturen aus der Demo laut textures/asset_licenses.txt. Lizenz der Terrain3D-Modelle im Wortlaut unten.
MIT License

Copyright (c) 2023-2026 Cory Petkovsek, Roope Palmroos, and Contributors.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

## Nadelwald

Die Nadelbaumvarianten verwenden das Profil pine_large und die Texturen pine_color.png und pine_color_1k.jpg aus derselben MIT-Bibliothek EZ Tree 1.1.0. Der Aufruf von prepare.mjs oben schreibt auch pine.json und spire.json. Im gleichen Arbeitsverzeichnis mit `blender -b --factory-startup -P "$root/tools/trees/bake.py" -- --pines` beide transparenten Cycles-Ansichten erzeugen. Im Spiel stehen sie als gekreuzte Flächen pro entferntem Baum auf dem Gelände. Keine Nadelbaum-Nahmodelle.

## Referenzzone am Festplatz · zweite Runde

* **Festplatzeiche**. Grundlage EZ Tree 1.1.0 mit MIT-Lizenz wie oben. Für das Nahmodell nach der normalen Generierung im selben Arbeitsordner `node prepare.mjs --hero` und `blender -b --factory-startup -P "$root/tools/trees/bake.py" -- --hero` ausführen. Dadurch bleibt die gebackene Fernansicht unverändert. Stammfuss, Astwinkel, Querschnitte und Blattverteilung unterscheiden sich vom Waldrand. Die vier Rindenkarten inklusive oak_ao_1k.jpg stammen aus dem EZ-Tree-Paket, Verzeichnis src/lib/assets/bark. Dort ist [Bark Brown 02 von Poly Haven](https://polyhaven.com/a/bark_brown_02) als Quelle angegeben ([CC0](https://polyhaven.com/license)). Die Eiche verwendet Albedo, Normale, Rauheit und Umgebungsverdeckung mit UV-Faktoren 1,45 × 0,47.
* **Borders.glb**. Eigene Geometrie aus `tools/model_beds.py` in Blender 4.3. Liguster, Segge, Schwingel, Hortensie und Salbei sind getrennte Meshes für die instanzierte Bepflanzung. Keine fremden Modelle oder Bildvorlagen im Export.
* **Holz der Terrasse**. Die projekteigenen Karten fir_colour.png und fir_relief.png werden durch `python tools/cedar_maps.py` mit NumPy, SciPy und Pillow erzeugt. Acht Bretter je 1,28 × 2,56 m, RGB-Normale und lineare Rauheit im Alphakanal der zweiten Karte. Emme.glb und Fete.glb enthalten die eigenen neuen Fensterprofile, Rinnen und Räder aus den Blender-Skripten model_home.py und model_fete.py.
* **Pflaster**. Die bereits lizenzierten Rock023-Karten von ambientCG (siehe oben) ergänzen die prozeduralen Fugen im Massstab 1,6 m pro Wiederholung. Die Glaseffekte und Kontaktverschattung sind eigene Shader. Die Fensterlage ist vom vorhandenen Gebäudemodell abgeleitet.

## Hortensien am Festbaum

Mophead.glb wurde mit Blender 4.3.2 aus der eigenen Geometrie in `tools/trees/hortensia.py` erzeugt. Der Aufruf `blender -b -t 2 -P tools/trees/hortensia.py` erstellt eine zusammenhängend exportierte Mesh-Ressource mit 3 240 Dreiecken in der höchsten Stufe. 46 Blütchen haben je vier gekrümmte Kelchblätter und eine eigene Mitte. Das Modell enthält keine Bilder oder Fremdmaterialien. Drei UV-Bereiche steuern Laub, Kelch und Blütenmitte in einem Godot-Material. Der Import erzeugt Detailstufen. Profil 0 schaltet auf das bestehende leichte Hydrangea-Mesh aus Borders.glb zurück. Die vorhandenen Quellen für Eiche und Pflaster stehen oben.
