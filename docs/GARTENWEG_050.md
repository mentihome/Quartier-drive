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
werden nicht als Käufe oder Missionen gebucht. Für Ofen, Futter und Schaukel
fehlen die Handkontakte. Auf der Schaukel sitzen und im Fass baden bleiben offen.

## Am Beet

[Vorher und nachher aus der Spielkamera](review/giessen-050/README.md)

E oder die Aktionstaste startet den Weg zur Kanne. Dieselbe Eingabe bricht
den Anlauf ab. Die Figur folgt der normalen Kollisionsbewegung, dreht sich
zum Beet und greift den oberen und den seitlichen Bügel. Erst danach hebt
sie die Kanne an. Die Kamera schwenkt zur näheren Seite, lässt sich weiterhin
drehen und kehrt nach dem Abstellen zur Schulter zurück. Ein Menüwechsel
löst den Griff. Das Beet wird erst feucht, wenn das Wasser fliesst.

### Modellwechsel für #9 und #10

Die Werte für [watering.gd](../game/scripts/watering.gd) stammen aus
[model_gardens.py](../tools/model_gardens.py). Koordinaten in Metern relativ
zur Kanne. Y zeigt nach oben. In der Ruhelage zeigt das Rohr nach +X.

| Kontakt | Lokale Position (X, Y, Z) | Ausrichtung |
| --- | --- | --- |
| Linke Hand am oberen Bügel | (0, 0.499, 0) | Tangente längs Z |
| Rechte Hand am Seitenbügel | (−0.25145, 0.24902, 0) | Bei 45 Grad am elliptischen Bügel |
| Brause | (0.465, 0.393, 0) | Mitte der Kappe, Auslass 5 cm entlang (0.218, 0.242, 0) |

Bei einem Austausch in #10 den Ursprung, beide Greifstellen, die Tangenten,
die Rohrmündung und die Auflage am Boden am neuen Mesh nachmessen. Die
Kamera und das IK-System verwenden den tatsächlichen Transform der Kanne.
Die Handballen liegen aussen um die Bügel. Die 5-mm-Grenze gilt für die
Abweichung vom Handziel. Sie misst keine Durchdringung einzelner Finger.
Die Strahlprüfung verfolgt die Mittelbahn bis zur Pflanzenhöhe. Sie erfasst
keine einzelnen Zufallstropfen.

[watering_contact.gd](../game/tests/watering_contact.gd) prüft das importierte
Mesh, sechs Erwachsene, beide Kameraseiten, E, Tastenwiederholung, Aktionsknopf,
Abbruch, Menü und Rückkehr. Die Konten und M15 bleiben unverändert.
Die private Besetzung und die angekündigte andere Metallkanne benötigen
eine eigene Prüfung. Das Kontrollskript läuft ausschliesslich mit fiktiven Figuren.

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
