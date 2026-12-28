# Roadmap NEIGHBORS

Für #8 als Nächstes die [PC-Strecke](docs/PC_TEST.md) auf geeigneter Hardware messen, die Pilotfigur aus #9 am gemeinsamen Stand prüfen und den Android-Updatepfad auf einem isolierten ARM64-Gerät nachweisen. Die temporären x86-64-Exporte dienen nur dem Emulatortest.

Der nächste Integrationsschritt nach #21 ist die Prüfung der sechs gegenwärtig steuerbaren Rollen im Derby, der Torwartbalance, der Hand- und Fusskontakte in Bewegung und des Android-Updates mit gesichertem Testprofil. Bildabnahme und Messungen auf echter PC- und Android-Hardware stehen aus.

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
