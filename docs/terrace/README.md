# Quartierwiese und Festplatz · Sichtprüfung #10

Ausgangspunkt ist [15ec046 aus #17](https://github.com/mentihome/Quartier-drive/commit/15ec046f8d03ea3ac2a85ef102315985fccadbe5). Die neuen Bilder und Videos verwenden den [Code bei b6e3f7a](https://github.com/mentihome/Quartier-drive/commit/b6e3f7a4f397d139997444935d608ea880e4ca7f). Die Hauptszene läuft in Godot 4.8 Stable unter Linux, GL Compatibility, Mesa llvmpipe, ohne private Profile. Die Vergleichsbilder hier stammen aus der lokalen Wiedergabe mit zwölf synthetischen Testmodellen. Die GitHub-Läufe nutzten die generischen Standardfiguren ohne externe Modelle. Die Bilder zeigen den Stand nach dem Aufbau der Tore und der kleinen Bühne. Die WebP-Bilder enthalten jeweils den gesamten Frame (1152 × 648).

© OpenStreetMap contributors (ODbL) und © swisstopo. [Geodaten und Quellen](../../game/world/DATA-LICENSE.md)

## Abend um 19 Uhr

| Ansicht | Vorher | Nachher |
|---|---|---|
| Platzrand | ![Platzrand vorher](before-rim.webp) | ![Platzrand nachher](after-rim.webp) |
| Übersicht C03 | ![Übersicht C03 vorher](before-field.webp) | ![Übersicht C03 nachher](after-field.webp) |
| Sitzbereich unter dem Baum | ![Sitzbereich unter dem Baum vorher](before-table.webp) | ![Sitzbereich unter dem Baum nachher](after-table.webp) |
| Bühne | ![Bühne vorher](before-stage.webp) | ![Bühne nachher](after-stage.webp) |
| Fassaden | ![Fassaden vorher](before-homes.webp) | ![Fassaden nachher](after-homes.webp) |
| Zugang | ![Zugang vorher](before-lane.webp) | ![Zugang nachher](after-lane.webp) |
| Eingang C00 | ![Eingang C00 vorher](before-entrance.webp) | ![Eingang C00 nachher](after-entrance.webp) |

## Gameplay und Originaldateien aus GitHub Actions

[Vorher, 21 Bilder](https://github.com/mentihome/Quartier-drive/actions/runs/52168309303/artifacts/17999900587) · [Nachher, 21 Bilder](https://github.com/mentihome/Quartier-drive/actions/runs/52168309303/artifacts/17999630808)

[Weg vorher, 20 s](https://github.com/mentihome/Quartier-drive/actions/runs/52168309303/artifacts/17998189688) · [Weg nachher, 20 s](https://github.com/mentihome/Quartier-drive/actions/runs/52168309303/artifacts/17999726451) · [Zugang, Derby und Rückkehr, 21,73 s](https://github.com/mentihome/Quartier-drive/actions/runs/52168309303/artifacts/17999044352)

## Reproduktion

Der [Aufnahmelauf](https://github.com/mentihome/Quartier-drive/actions/runs/52168309303) enthält die vollständigen Aufnahmen für 14 Tage. Der [Ablauf im Aufnahmecommit](https://github.com/mentihome/Quartier-drive/blob/b6e3f7a4f397d139997444935d608ea880e4ca7f/.github/workflows/terrace-review.yml) bleibt im Git-Verlauf. Die temporäre Aufnahmekonfiguration wird nicht Teil der gemeinsamen CI.

Das gleiche [Skript](../../tools/terrace_review.gd) ausserhalb des Checkouts aufbewahren und für beide Revisionen verwenden. Für jeden Lauf ein frisches XDG_DATA_HOME und einen eigenen leeren Ausgabeordner wählen. Vor dem Aufnehmen aus dem Stammverzeichnis `godot --headless --path game --editor --import --quit` aufrufen. Für den lokalen Vergleich das mit #14 erzeugte vollständige synthetische Atelier wie [hier beschrieben](../summer-review/README.md) einbinden und den Parameter `cast` hinter `views` und `walk` ergänzen. Lokale Vergleichsbilder und Kistenlauf wurden mit 12 Bildern/s aufgenommen, der lokale Kistenlauf in 640 × 360. Die 21 Bilder pro Stand entstehen bei 09.30, 19.00 und 21.20 Uhr. Trocken, Stufe Hoch, 61° Sichtfeld, C00 bei 4,8 %, C03 bei 15 %, Platzrand 1,65 m über Gelände. Die Geländeänderung verschiebt die Höhe der bodenbezogenen Kameras. Die übrigen Standorte und Ziele sind fest. Laufende NPCs können in die Sichtlinie treten.

```sh
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$VIEWS" godot --path game --audio-driver Dummy --fixed-fps 15 --resolution 1152x648 -s "$REVIEW" -- views
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$WALK" godot --path game --audio-driver Dummy --fixed-fps 12 --resolution 800x450 -s "$WALK_SCRIPT" -- walk
XDG_DATA_HOME=$(mktemp -d) CORRIDOR_CAPTURE="$DERBY" godot --path game --audio-driver Dummy --fixed-fps 15 --resolution 800x450 -s "$REVIEW" -- match
```

WALK_SCRIPT verweist auf [capture_corridor.gd](../../tools/capture_corridor.gd) aus b6e3f7a. Der Weg führt mit der Trikotkiste vom Garagenausgang zur Ablage am Baum. Das Skript gibt Bewegung und Kameradrehung vor. Die Steuerung verwendet den Sprint. Für den Derbyclip ist M06 vorbereitet. Die Figur läuft zur Interaktion, startet den Anpfiff und kehrt nach dem Spiel zurück. Der 3v3-Modus verwendet weiterhin eine räumlich getrennte Arena von 14 × 22 m mit eigener Ballsimulation. Eine Zusammenführung der Spielflächen erfordert die Abstimmung mit #8 und #12.

## Messergebnisse und weitere Arbeit

- **Spielfeld verbessert.** Die ursprünglichen 425 Höhenwerte reichen von −10,642 bis −3,558 m. Der örtliche Umbau ist ein bewusster Eingriff in die Spielgeometrie. Die 12 × 8 m grosse Fläche liegt jetzt auf −4,65 m mit 0 % Gefälle. An allen Punkten im 0,5-m-Raster betrug die gemessene Abweichung zur Kollision 0 m. Torpfosten stehen auf dieser Ebene. Die Linien liegen als Markierung knapp darüber. Die äusseren Böschungen und die Sicht aus allen Anlaufrichtungen weiter prüfen.
- **Zugang verbessert.** Der Test prüft den Rückweg nach dem Laden, den Bühnenbau, die Kamerafahrten und die eigenständige Rollstuhlstrecke von (−23,5, 13) bis (−21,1, 13). Frühere Fassungen verhinderten die Rollstuhlfahrt bzw. den Aufstieg zur Bühne. Die Steigungsgrenze blieb unverändert. Kein Nachweis für barrierefreie Nebenwege.
- **Natur, Beleuchtung und Materialien verbessert.** Die Bilder zeigen verzweigte Kronen, Blattschatten, blühende Beete, Tischlaternen und den gestuften Himmel. Kronenvolumen, wiederholte Hausformen, flache Strassenanschlüsse, die Fernsicht und die Oberflächen der Bühne wirken weiterhin stilisiert. Nächster Schritt ist die Nahsicht mit stärkerer Materialtiefe und weniger regelmässigen Pflanzengruppen.
- **Leistung offen.** Im GitHub-Lauf ohne externe Modelle benötigt der Blick vom Rand 662 Zeichenaufrufe und 637236 Primitive, die Häuseransicht 1137 und 1712563. Das Hochprofil ist aufwendiger als die Basis. Weitere Distanzstufen und Messungen von Framezeiten und Speicher auf PC-GPU und Android sind erforderlich. Im Derby betrug der Median der Aufnahmeintervalle einschliesslich Auslesen und JPEG-Kodierung 232 ms, das 95. Perzentil 378,5 ms. Godot meldete am Ende der Sequenz 122975170 statisch belegte Bytes. Der feste Aufnahmetakt ist keine Hardwarebildrate.
- **Abnahme offen.** Bei einzelnen Aufnahmeläufen meldet Godot beim Beenden noch zwei Ressourcen, auch mit der Ausgangsversion. Die Figurenqualität gehört zu #9. Die komplette Spielrunde auf dem sichtbaren Platz, die visuelle Übereinstimmung mit der privaten Vorlage und die Freigabe durch Creative Direction stehen aus.

