# Festwiese gegenüber Haus 3 · #10

PR #20 baut auf dem gemeinsamen Stand [87dd6de in #21](https://github.com/mentihome/Quartier-drive/pull/21) auf. Der aktuelle Grafikstand ist [6969f34](https://github.com/mentihome/Quartier-drive/commit/6969f34fc619bc6f7dbd92584fa54259c002df5c). Alle Bilder stammen aus der Hauptszene in Godot 4.8 Stable. WebP, unbeschnitten, 1280 × 720, Stufe Hoch, 49° Sichtfeld, trockener Sommertag, vorbereitete Tore und kleine Bühne, HUD ausgeblendet. Für den festen Vergleich werden neutrale Figuren verwendet. Personen bewegen sich im Spiel.

| Kamera | 2a4171e · zuvor | 6969f34 · gemeinsame Wiese |
|---|---|---|
| Eingang, 19 Uhr | ![Einfahrt zuvor](../sommerhang/gate-1140.webp) | ![Einfahrt heute](gate-1140.webp) |
| Strasse, 19 Uhr | ![Strasse zuvor](../sommerhang/garden-1140.webp) | ![Strasse heute](garden-1140.webp) |
| Eingang, 9.30 Uhr | ![Morgen zuvor](../sommerhang/gate-570.webp) | ![Morgen heute](gate-570.webp) |
| Eingang, 21.20 Uhr | ![Nacht zuvor](../sommerhang/gate-1280.webp) | ![Nacht heute](gate-1280.webp) |

Die vier Bildpaare verwenden dieselben Posen mit GL Compatibility. Der vorherige Spielstand enthält noch den separaten Quartierplatz. In #21 hat #8 die Missionsanker, das ebene Gelände, die Heimpartie, Filmwege und die Übernahme älterer Spielstände zusammengeführt. Das Auswärtsturnier bleibt separat. Der aktuelle Grafikbranch übernimmt diese Lösung.

| Festbaum und Bühne | 14 × 22 m grosses Heimfeld |
|---|---|
| ![Tisch, Baum und Bühne](picnic-1140.webp) | ![Quartierplatz mit Trampolin](pitch-1140.webp) |

## PC-Profil

![Forward+ am Eingang](pc-gate.webp)

| Etwas näher an den Garagen | Gegenüber der dritten Querstrasse |
|---|---|
| ![Blick vom Parkplatz](pc-overview.webp) | ![Wiese und Heimfeld](pc-court.webp) |

Die PC-Aufnahmen sind ein Vulkan-Test mit Mesa llvmpipe auf der CPU. Forward+ wählt auf dem Desktop die hohe Stufe mit SSAO, ACES, dezentem Glow und kaskadierten Schatten. MSAA bleibt auf Softwaregeräten aus. Das Profil lässt sich mit `--rendering-method forward_plus --rendering-driver vulkan` starten. Standard bleibt GL Compatibility. Android startet mit der kleinen Stufe ohne dynamische Sonnenschatten und ohne die zusätzliche Ziegelgeometrie. F7 wechselt die Stufen. Die 1K-Materialdaten nutzen Mipmaps und die vorhandene S3TC-/ETC2-Komprimierung.

Eine Stichprobe am Eingang bei 19 Uhr meldete 1’294 Zeichenaufrufe und 2’822’909 Primitive in Forward+. GL Compatibility meldete 1’297 Aufrufe und 2’829’079 Primitive. Die Zähler umfassen Schatten und weitere Durchgänge. Für die neu integrierten Figuren, Blätter und Ziegel stehen GPU- und Android-Messungen aus.

## Reproduktion

Nach dem Import mit Godot 4.8 unter Linux für jeden Aufruf separate leere Ausgabeverzeichnisse verwenden. Die Skripte auf dem Grafikbranch vom Stammverzeichnis aus starten.

```sh
godot --headless --path game --editor --import --quit
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$GL" godot --path game --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 -s "$PWD/tools/terrace_review.gd" -- panorama
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$PC" godot --path game --rendering-method forward_plus --rendering-driver vulkan --disable-vsync --audio-driver Dummy --fixed-fps 15 --resolution 1280x720 -s "$PWD/tools/terrace_review.gd" -- panorama preview quick
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$WALK" godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 800x450 -s "$PWD/tools/capture_corridor.gd" -- walk evening stroll
```

[Spielweg in M01](m01.mp4). Der Eingabetest holt die Kiste ab und nimmt den Weg ab Garagenausfahrt bis zur Abgabe auf. Die Figur geht ohne Sprint. Die Kamera blickt kurz zu den Häusern und dreht zum Festplatz. Der Clip entstand vor der letzten Materialrunde und der kleinen Belagskorrektur an der Einfahrt. 348 Bilder bei festen 12 Bildern/s, auf 640 × 360 verkleinert. Keine Echtzeitmessung. Für das Derby dient der gemeinsame Test `game/tests/derby_reel.gd`.

## Kartengrundlage und offene Punkte

- Die spielbare Wiese ist eine bewusste Abweichung von der Karte. Vier unbespielte Gebäudehüllen entfallen samt Kollision und zwei Zufahrten enden am Wiesenrand. Die Quelldatei bleibt erhalten. Mit `-- survey-layout` bleiben diese Hüllen und Strassen im Spiel. Die vier begehbaren Häuser, Garagen, Einstiegspunkte und Missions-IDs bleiben in beiden Varianten gleich.
- Die amtliche CityGML-Kachel 1168-32 war wegen HTTP 403 am Netzwerkfilter nicht abrufbar. Die Hauskörper sind weiter aus Grundrissen abgeleitet. Sichtbar bleiben regelmässige Fassaden, vereinfachte Kronen und die vereinfachte Talbebauung. Die Qualität der privaten Vorlage ist noch nicht erreicht.
- Die gekrümmte Ziegelgruppe stammt aus [einem eigenen Blender-Modell](../../tools/make_pantiles.py). [Materialgenerator](../../tools/world_surfaces.py) und Vegetationsgeometrie stammen aus dem Projekt. Keine fremden Modelle oder privaten Referenzen im Nachweis.
- © OpenStreetMap contributors (ODbL) für Grundrisse und Wege, © swisstopo für das Höhenmodell. [Quellen und Bedingungen](../../game/world/DATA-LICENSE.md).
