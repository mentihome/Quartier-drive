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
