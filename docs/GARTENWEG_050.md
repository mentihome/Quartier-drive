# Gartenweg · Integration in #21

Der Spielstand kombiniert den Garage-Cup aus 30c0019 mit den Änderungen aus
[#32 bis 66611f2](https://github.com/mentihome/Quartier-drive/tree/66611f2c22028041bfe703c28b5d420df3182fac/docs/review/gaerten).
Dort sind der ursprüngliche Rundgang und die Vergleichsbilder des Weltbauers
zu sehen. Die Änderungen an Häusern, Garage, Baum und Gärten stammen aus
5bd7336, ce08f64 und 1c2e341. Der Zugangstest für die gemeinsame Fassung
liegt in [hill_access.gd](../game/tests/hill_access.gd).

## Im Spiel

Von der Garage dem Weg bergauf folgen. Hinter den Häusern dem Grasstreifen
an der Mauer entlanggehen. Mit freien Händen am Ofen die Aktion drücken. Nach
vier Sekunden die Pizza herausnehmen. Am Fass schaltet dieselbe Taste die
Düsen ein und aus. Beim Beet giessen und am Gehege die Hasen füttern.
Die Schaukeln stehen auf der Festwiese und lassen sich anstossen.

Die Aktion nutzt die bisherige Taste E und den Touch-Knopf. Auftragspersonen,
Türen und Gegenstände in Reichweite behalten Vorrang. Die fünf Tätigkeiten
laufen innerhalb der Sitzung. Pizza, Wasser, Futter und Schaukelbewegung
werden nicht als Käufe oder Missionen gebucht. Hände und Körper sind noch
nicht auf diese Tätigkeiten abgestimmt. Auf der Schaukel sitzen und im Fass
baden sind noch offen.

## Integrationsprüfung

- Der Weg über Ofen, Fass, Beet und Gehege bis zum Festbaum misst etwa
  234 Meter. Die Figur legt ihn im Test mit 80 und 98 cm breitem Prüfkörper
  zurück. Die Kamera gehört zum Spiel. Die Startposition und M15 sind vorgegeben.
- Der seitliche Anlauf prüft Mauer, Böschung, Draht, Zaun, Frühbeet,
  Gemüsebeete, Ofen, Gehege, Fass und Schaukel mit Sprint und Touch.
  20 Kontakte in der gemeinsamen Szene, dazu die 46 bisherigen Anläufe.
  Der Grasweg blieb in beiden Richtungen bei beiden Breiten passierbar.
- Für neun zusätzliche Speicherpositionen erzeugt der Test eine Figur im
  neuen Hindernis. Nach dem Laden steht sie daneben und kann losgehen.
  M01, alle sechs Konten, die gespeicherte Datei und die Sicherung werden
  vor dem Fortsetzen geprüft. Das Spiel verschiebt gültige Positionen nicht.
- Die Tests für den bisherigen Kinderweg, Rollstuhlräder, Bühne, Markt,
  Kamera, Garage-Cup und Speicherintegrität liefen in derselben Arbeitskopie.
  Die breitere Kapsel ersetzt keine Prüfung von Gefälle und Wendekreis mit
  dem steuerbaren Rollstuhl.

## Bodenkontakt am Garagenhof

Auf der Rückansicht in 5756a6d verschwanden die Schuhe im sichtbaren
Asphalt. Vor dem letzten Tor liegen zwischen dem Gelände und dem Belag
16,8 cm. Für den Belag fehlte die Abfrage in der Höhenberechnung der Figuren.

Jetzt nutzen Figuren, Sohlen und Kontaktschatten die Dreiecke aus dem
sichtbaren Garagenhof samt Strassenkurve. Wo sich Flächen überlappen, gilt
die höhere. Auf dem Belag greift das vorhandene Schrittgeräusch für Asphalt.
Die Physik des Spielers und die gespeicherten Koordinaten bleiben unverändert.

[garage_floor.gd](../game/tests/garage_floor.gd) prüft 20 Punkte, die
Überlappung mit der bisherigen Strasse, die Wiese daneben und den Weg
auf die Tore zu. Der Test erfasst die Höhe des Modells und der Spielerkapsel.
Einzelne Zehenspitzen während des gesamten Schritts sind damit nicht vermessen.

## Wiederholen

Unter Linux mit Godot 4.8 im Projektstamm. Die reguläre Prüfreihe verwendet
isolierte Profile und prüft die neuen Kontakte und Speicherpositionen mit.

```bash
export GODOT=godot
bash tools/check_game.sh
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --headless --fixed-fps 10 -s "$PWD/tools/garden_walk.gd" --quit-after 1900 -- standard
XDG_DATA_HOME=$(mktemp -d) "$GODOT" --path game --headless --fixed-fps 10 -s "$PWD/tools/garden_walk.gd" --quit-after 1900 -- wide
```
