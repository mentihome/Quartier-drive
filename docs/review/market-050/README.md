# Vom Garten zum Apfelstand

Die Videos zeigen die gemeinsame Hauptszene aus dem normalen M01-Spiel. Der [geprüfte Stand 35f225a](https://github.com/mentihome/Quartier-drive/commit/35f225a1d7c960c8400b639cf2167a0b83b08be4) enthält den [Markt aus #28](https://github.com/mentihome/Quartier-drive/commit/8ed093199d9e133fbf03cab0f36ccda067d1c31a) und dessen Anbindung an die bestehende Kampagne. Alle Personen in den Bildern nutzen die öffentlichen fiktiven Modellrollen.

[Durchgehende Verkaufsrunde](Apfelmarkt-35f225a.mp4) · [Weg vorher und nachher](Marktvergleich-35f225a.mp4) · [Steuerung und Prüfablauf](../../APFELMARKT_050.md)

![Erster Kunde nimmt den Apfel am Stand entgegen](handoff-35f225a.jpg)

## Die vollständige Runde

Godot 4.8 stable, GL Compatibility mit llvmpipe unter Linux. Der Eingangstest sendet echte Eingabeereignisse an das Spiel und führt die Kamera. 686 Bilder in 768 × 432, stumm, vorgegebene 15 Bilder pro Spielsekunde. Es gibt keinen Szenenwechsel und keine Positionssprünge. Die Bildrate sagt nichts über ein Telefon oder einen Gaming-PC aus.

| Am Stand | Äpfel im Korb | Persönliches Guthaben |
| --- | ---: | ---: |
| Vor der ersten Bestellung | 6 | 100 QF |
| Erster Verkauf nach rund 29 Sekunden | 5 | 102 QF |
| Zweiter Verkauf nach rund 36 Sekunden | 3 | 106 QF |
| Dritter Verkauf nach rund 43 Sekunden | 0 | 112 QF |

Das Clubkonto behielt 250 QF. Der Test kontrollierte die persönliche Buchung, den gespeicherten Vorrat und die Menge, die der Gast davonträgt. Die exakte Fingerhaltung aller Rollen, eine durchgehende Nachfrage über mehrere Tage und die Eingabe auf echter Zielhardware sind offen.

## Der direkte Vergleich

Links läuft die erste Figur im [Vorgänger 526dbee](https://github.com/mentihome/Quartier-drive/commit/526dbee5ca24a3092ae3c0f03079b4c1a1e07f14) vom Start zum ersten Garten und zum Parkplatz. Rechts folgt dieselbe Figur dem gleichen Weg mit dem voll beladenen Korb. Alle neun erreichten Wegpunkte stimmen in der horizontalen Ebene bis auf höchstens 0,33 mm überein. Die Kamera beim Loslaufen dreht sich nach dem Griff anders. Im rechten Bild sind die 123 zusätzlichen Bilder vom Pflücken und Aufheben übersprungen, damit beide Wege zeitlich zusammenpassen.

## Reproduktion der Verkaufsrunde

Nur aus einem sauberen, öffentlichen Projektstand ohne lokale Figuren-, Ton- oder Storydateien aufnehmen. Der automatische Test benötigt ein eigens markiertes, neues Speicherdatenverzeichnis. Von der Projektwurzel in einem Linux-Fenster aus starten.

```bash
export XDG_DATA_HOME=$(mktemp -d)
export MARKET_FRAMES=$(mktemp -d)
mkdir -p "$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS"
touch "$XDG_DATA_HOME/godot/app_userdata/NEIGHBORS/orchard-test"
godot --headless --editor --path game --import --quit
godot --path game --display-driver x11 --audio-driver Dummy --rendering-method gl_compatibility \
    --resolution 768x432 --disable-vsync --fixed-fps 15 -s tests/orchard_sales.gd -- --continuous
ffmpeg -framerate 15 -i "$MARKET_FRAMES/%04d.jpg" -c:v libx264 -crf 25 -pix_fmt yuv420p \
    -movflags +faststart -an "$MARKET_FRAMES/Apfelmarkt.mp4"
```
