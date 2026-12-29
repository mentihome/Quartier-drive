# Prüfbericht – 27.12.2026

## Integrationsstand #21

Der [Prüfbericht zum Turnier und Fest](docs/review/season-050/README.md) trennt die beiden Kampagnenwege, die Tests mit vorbereiteten Spielständen, den synthetischen Kader und die offenen Geräteprüfungen. Den jeweiligen geprüften Commit zeigen die [Prüfläufe im Pull Request](https://github.com/mentihome/Quartier-drive/pull/21/checks).

Die gemeinsame Version aus #17 hat einen [eigenen Prüfbericht](docs/review/integration-050/README.md). Die folgende Tabelle bleibt als Historie erhalten.

Godot 4.8 stable, exakte geprüfte SHAs. Automatisierter Test ist kein physischer Gerätetest.

| Basis | Ergebnis | Grenzen |
|---|---|---|
| c507e7498d883fa9c84985547e60067b4f535dcd | 4/4 Python-Kartentests; Godot Import, smoke, recovery, route, summer unabhängig in frischem Checkout bestanden. [CI 52122960576](https://github.com/mentihome/Quartier-drive/actions/runs/52122960576) success Import/Start/ARM64/Signatur. | Einzelne Positions-/Tor-/Timing-Simulationen. Keine Geräteannahme. BUG-001 separat reproduziert. |
| #7 / 72c21fb2bbfd3ac2f1bb11ae135f6df8fb585cee | unabhängige 4 Python-Tests; story_registry, chapter_one, smoke, recovery, route, summer Exit 0, keine SCRIPT ERROR/ERROR in den sechs Testläufen. Import erst mit Editor-Settings-Warnung in Sandbox; Wiederholung isoliert mit XDG_CONFIG_HOME/CACHE/ DATA ohne ERROR, rc0. | Kapitel 1 beide Pfade, Figurwechsel, Save, einmalige Rewards; simulierte Eingaben/Tore, nicht realer Android-Test. PR berichtet eigenen Export; [CI 52123922243](https://github.com/mentihome/Quartier-drive/actions/runs/52123922243) success. |
| #4 / 9ff3b9f | [CI 52117346650](https://github.com/mentihome/Quartier-drive/actions/runs/52117346650) grün | Vorgängerbranch, kein integriertes Spiel |
| #14 / d7ef306 | PR berichtet lokale Python/Godot/Character-/Exporttests; unabhängige kombinierte Prüfung noch offen. | Private GLBs/visuelle Qualität nicht öffentlich verifizierbar; kein realer Gerätetest. |
| #15 / cc4a504 | PR berichtet lokale Kartentests, Godot Import/Start, smoke/recovery/route/summer/world_graphics. | unabhängiger Feature-Test und Zielhardware offen. |
| Dot-Textpaket | 48 Overlay-Einträge (47 Steps + N03) vom Loader story_registry.gd auf #7 erfolgreich eingelesen, bestehende Choice-Keys/Save-Order erhalten; Godot Test DOT DE-CH PACK PASS. | Texte keine neuen Spielmechaniken, optionales lokales Paket. |

## Abnahme 0.5 noch erforderlich
Nach Zusammenführung #7/#14 + Save-Fix: vollständige Godot-Regression, tatsächliche Bewegung/Dialogszenen, Figurwechsel/Carry/Room/Restore, Story/Reward, Fussball/Turnier, APK aus sauberem Checkout, App-Upgrade ohne Datenverlust, Screenshots/Gameplayclips, Android-Gerät und PC testen. Kein Release/Store ohne Freigabe.

## Kombinierte lokale Integrationsprobe 27.12., 15:47 CH
#7 72c21fb2bbfd3ac2f1bb11ae135f6df8fb585cee + #14 b5273d0dc1ddfc7fe2ec7170a908f318628fdd17 + #15 cc4a5049ff186e320f235c0e393fd86519383064 ohne Git-Konflikte im lokalen Checkout, Merge-Commit ec6bf0bc468e08cf8258715fd4f75be73f509bfe nicht gepusht. Godot-Import clean; 9/9 Python und story_registry/chapter_one/smoke/recovery/route/summer/characters/world_graphics alle Exit 0, keine SCRIPT ERROR/ERROR. Characters: full roster=false (generische Fixtures, kein privates GLB-Set). character_studio nicht durchgeführt: Test verlangt --test-studio plus separates leeres Atelier mit CC0-Basisdatei; beim fehlenden Setup Exit 2. Kein privater Asset-/Geräte- oder kombinierter APK-Test. Kein GitHub-Merge; erneute Prüfung nach Save-Fix #8 / aktuellem Head.
