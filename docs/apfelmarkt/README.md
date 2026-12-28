# Vom Garten zum Quartiermarkt · #10

[Spielaufnahme mit Ton](Marktrunde.mp4) · [Modellquellen, Anker und Schnittstellen](../../game/world/market/README.md) · [Bauauftrag](https://github.com/mentihome/Quartier-drive/issues/10#issuecomment-8164068478)

Der abgegrenzte Spielcode ist Commit `8ed0931` auf dem mit #21 abgeglichenen Stand `526dbee`. Die Integration kann diesen einzelnen Commit prüfen, ohne frühere Haus- oder Kollisionsänderungen aus #28 nochmals zu übernehmen. Das Spiel bleibt im bisherigen Projekt.

## Selbst spielen

Godot 4.8 im Projektstamm nach dem Import starten.

```sh
XDG_DATA_HOME=$(mktemp -d) godot --path game -- --tour-play --market-zone
```

Vom Start aus zum Baum vor dem ersten Haus gehen. Zwischen Stamm und Querstrasse beim Korb stehen. Sechsmal über die Taste H oder die Bildschirmaktion pflücken, dann den Korb aufnehmen. Über die Quartierstrasse Richtung Garagen laufen. An der rot-weissen Markise auf der freien Tischseite abstellen. Danach folgen Glacewagen und Waschannahme. Das Gerät steht am weissen Auto auf der anderen Strassenseite. Das Menü beendet die Probe. Mit `--tour-low` als weiterem Spielargument ist das reduzierte Profil aktiv.

Die normale Story behält den Wagen zu Hause. Die Probe verschiebt denselben Wagen mitsamt Kollision an den Markt. Der Korb ist unabhängig von den bisherigen Story-Gegenständen. Der Probelauf simuliert den physischen Transport ohne Kontobuchung. Für die Kampagne fehlen die Anbindung der Besitzrechte, das zeitgesteuerte Nachwachsen, Kundensimulation, Verkäufe und bezahlte Autowäsche durch #8. Der Waschplatz hat Werkzeug und Griffziele, noch keinen aktiven Waschvorgang.

## Direkt aus Godot

| Vor dem Bau | Nach dem Bau |
| --- | --- |
| ![Wiesenrand am Parkplatz](Vorher.webp) | ![Markt am selben Wiesenrand](Nachher.webp) |
| **Forward+** | **Mobilprofil im Desktop-Renderer** |
| ![Forward+](Forward.webp) | ![Mobilprofil](Mobil.webp) |

[Parkplatz](Parkplatz.webp) · [Stand](Stand.webp) · [Waschplatz](Waschplatz.webp) · [Baum](Baum.webp) · [Fruchtzweige](Apfel.webp) · [Voller Korb](Korb.webp)

Die Vergleichskamera bleibt bei 55° Öffnungswinkel, 18.10 Uhr und klarem Himmel an derselben Stelle. Vorher und Nachher nutzen GL Compatibility mit Stufe 2. Die Aufnahmen zeigen den Zustand vor dem Markt auf 6f4b353 und danach mit den neuen Zweigankern. Die Bildserie zeigt den vollen Korb mit 18 Äpfeln als separaten Visualisierungstest. Im Film werden sechs einzeln gepflückt. Die Steuerung läuft mit automatisierten Touch-Bewegungen, Tastatureingaben und Klicks im normalen Third-Person-Controller, ohne Sprünge zwischen Stationen. Nur die Ausgangsposition ist vorgegeben. Die 35 Sekunden wurden in Godot mit 1280 × 720 und 12 Bildern pro Sekunde aufgenommen. Die PR-Fassung ist auf 960 × 540 verkleinert. Der unveränderte Spielmix wurde um 6 dB angehoben.

Die erste Sichtprüfung zeigte eine vom Fahrzeug verdeckte Rolle, durch das Pflaster ragendes Gras und fast schwarze Baumkronen. Rolle und Sprühlanze stehen nun zur Gasse hin, die Pflasterfläche ist vom Bewuchs ausgespart. Nach der Lichtkorrektur wurden die anfangs regelmässigen Fruchtgruppen durch exportierte Zweiganker ersetzt. Das reduzierte Profil zeigt noch harte Übergänge beim Bewuchs und hat keine dynamischen Sonnenschatten. Fahrzeug und entfernte Gebäude bleiben stilisiert.

## Reproduzieren und prüfen

```sh
export MARKET_VIEWS=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --fixed-fps 15 -s ../tools/market_views.gd
export MARKET_VIEWS=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) godot --path game --rendering-method forward_plus --audio-driver Dummy --resolution 1280x720 --fixed-fps 15 -s ../tools/market_views.gd
XDG_DATA_HOME=$(mktemp -d) godot --path game --rendering-method gl_compatibility --write-movie /tmp/market.avi --fixed-fps 12 -s tests/market_walk.gd -- --tour-play --market-zone --tour-low
XDG_DATA_HOME=$(mktemp -d) godot --headless --path game --fixed-fps 15 -s tests/market_access.gd --quit-after 5000 -- --tour-play --market-zone --tour-low
```

- market_walk und market_access sind in tools/check_game.sh eingetragen. Alle acht Gärten, die drei Kundenwege und die Transporte ab 01a und 04b wurden begangen. Der Abbruch nach begonnenem Pflücken stellt die Frucht wieder her. Bei erfolgreicher Lieferung steht der Korb am Tischanker. Geld und Testslot bleiben unberührt.
- 46 bisherige Anläufe, vier Gartenanläufe und acht neue Anläufe gegen Baumstamm, Stand, Wagen und Schlauchrolle mit Sprint und Touch bestanden. Vier zusätzliche blockierte Positionen fanden Platz. Je 26 Stichproben der vier Garagenachsen mit 0,97 m Radius waren frei von neuen Hindernissen. Vorhandene parkierte Autos bleiben an ihren Positionen. Eine Fahrzeug-Fahrsimulation steht aus.
- Beide M01–M27-Pfade, je 27 einmalige Auszahlungen, Turniersieg +120 QF und Platzierung +50 QF, je N03 mit Neuladen und +45 QF. Werkstattzugänge, sieben synthetische Ladepositionen, Save-Integrität, HUD, persönliche Distanz, Rollstuhlwege, Gespräch auf dem Podest, beide Bühnengrössen und Feldgeometrie bestanden. 26 Python-Tests, Godot-Import, Start und ausgewählte Tests lokal ausgeführt.
- Linux, Godot 4.8, Mesa llvmpipe. In der Marktübersicht meldete Godot 562 Zeichenaufrufe und 969684 Primitive in Forward+, im GL-Mobilprofil 279 und 223767. Am Baum waren es 809 und 1576312 bzw. 446 und 594894. Das sind Werte der ganzen Ansicht einschliesslich Umgebung. Der aufwendigste Blick bleibt der Baum vor dem Haus. Nächster Schritt ist eine feinere Aufteilung der sichtbaren Vegetation in diesem Bereich. Festes Aufnahmeintervall und Software-Rendering erlauben keine Bildratenzusage für PC oder Telefon. Ein echtes Android-Gerät und die Ziel-GPU wurden nicht getestet.
