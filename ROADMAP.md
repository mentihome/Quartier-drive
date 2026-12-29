# Roadmap NEIGHBORS

Die Sicht auf den Rollstuhl, den Abstand zu beiden Mikrofonen und die Gesichtsreaktionen in C16 mit dem nächsten Kader aus #9 abnehmen. Den Webtest auf dem vollständigen Figurenpaket aus #33 wiederholen. Für Android fehlen die Abnahme auf ARM64 und die Messung mit realer Touchbedienung.

N02 und N03 auf dem Android-Gerät mit Touch und dem nächsten Kader prüfen. Für N01, N04, N05 und N06 bleiben eigene freiwillige Abläufe offen. Der Nachtwechsel soll keine laufende Hauptmission abschliessen.

Den Garage-Cup mit den nächsten Figuren aus #9 prüfen. Am Hangweg aus #10 die Sicht aufs Gehege, Handkontakte und das Manövrieren mit dem Rollstuhl prüfen. Für die Testgeräte bleiben Lenken, Kameraschwenks und das Rollgeräusch auf der Wiese zu beurteilen.

Nach [Ballsicht](docs/BALLSICHT_050.md) und [Schussanlauf](docs/SCHUSSANLAUF_050.md) die ganze Bewegung von der Ballannahme bis zum Ausschwingen prüfen. Auf Rückpraller, Standbein, Oberkörper und Schnittpunkte von Schuh und Ball achten. Die Sicht auf beide Tore und die Mitspieler auf schmalen Bildschirmen und PC vergleichen.

Die nächste Abnahme für #8 ist der Hardwarevergleich mit der [PC-Strecke](docs/PC_TEST.md) und der im Spiel verfügbaren Messung. Für Android stehen ein Update mit einer gesicherten synthetischen Installation auf ARM64 und ein Lauf bei Betriebstemperatur aus. Der [Integrationsbericht](docs/review/season-050/README.md) beschreibt den Stand von Figuren, Kamera, Turnier, Shop und Setlist.

Nach [Markt und M16](docs/GLACEMARKT_050.md) sowie [Autowäsche](docs/AUTOWAESCHE_050.md) ist die [Wäschehilfe](docs/WAESCHE_050.md) mit dem Kampagnenfortschritt geprüft. Die [Laubhilfe](docs/LAUBHILFE_050.md) ist in den sechs zugeordneten Gärten mit beiden Kampagnenpfaden geprüft. Für #8 folgen Strassenreinigung und Abfalltransport, die Einladungen für zwei weitere Gärten und die getrennte Pflege des Fussballfelds. Nach dem [Kombitest](docs/KOMBI_050.md) bleiben das Einsteigen und die Bedienung der Türen offen.

Die sechs Erwachsenen und der Pilot wurden im automatisierten Derby geprüft. Offen bleiben Fusskontakte in Kurven und bei abrupten Richtungswechseln, Griff und Mimik mit den endgültigen Modellen, Torwartbalance im manuellen Spiel, weitere Nachtgeschichten und der Vergleich mit den privaten Vorgaben.

Ein gemeinsames Projekt game/, Godot 4.8, offline, Android/PC. Status nur nach Nachweis. Abhängigkeiten haben Vorrang vor Wunschdatum.

- **0.5.0 – Zusammenführen (P0)**: #8 Save-/CI-Vertrag, #7 Story-Kapitel 1 und #14 Figuren; getrennt integrieren, pro Merge Regression. #10 Wege/World-IDs, #12 funktionierenden Fussball erhalten, #13 grundlegende Bedienung. Ein Build mit unveränderter App-ID, Upgrade- und Geräteprüfung; Release-Draft #6. Kein 0.5-Tag, bis Integration und Abnahme stimmen.
- **0.6.0 – Grafik:** lokale individualisierte Figuren, Rig/Animation, LOD, zugängliche Routen, Haus-/Innenräume, Vegetation und Licht, reproduzierbarer Messpfad auf Zielhardware.
- **0.7.0 – lebendiges Quartier:** Dialog-/Missionsgraph statt festem Step-Zähler (koordinierte Migration), Beziehungen und Tagesabläufe, M04–M27 schrittweise ausbauen, Nebenmissionen, Endloslogik.
- **0.8.0 – Aktivitäten und Wirtschaft:** individuelle Aktivitäten, Pass/3v3, Turnier, Shop/Inventar, Nacht-Ereignisse N01–N06, Wiederaufnahme und einmalige Vergütung; Kulisse und Aktionen getrennt.
- **0.9.0 – ganze Geschichte:** alle acht Kapitel, Entscheidungen/alternative Enden, Audio (nur autorisiertes lokales Material), Zwischensequenzen, Endlosmodus, Optimierung, Gerätetests.
- **1.0.0 – vollständige Version:** stabile PC-/Android-Builds, echte durchgespielte Geschichte, QA und Freigabe. Keine Store-Publikation ohne Auftrag.

## Freigabefolge 0.5
1. #8 Save-Validierung, Restore/Guard, CI-Schnittstellen.
2. #7 unabhängig geprüft, rebasen/reviewen und gemeinsam testen.
3. #14 auf aktuellem Stand prüfen; Rollen, Figurenwechsel und Save zuerst, zugehörige UI/Asset-Integration gemeinsam abstimmen.
4. Welt-/Gameplay-/UI-Teil-PRs prüfen; keine doppelten Module, jeweils gesamter Regressionstest.
5. #6 erst dann als Release-Kandidat; Gerätetests und Abnahme separat protokollieren.
