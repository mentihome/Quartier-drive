# NEIGHBORS – Project status
Aktueller [Integrationsstand #17](DEVELOPMENT_STATUS.md) mit neuerem Weltstand und Prüfprotokoll. Die folgenden Tabellen dokumentieren den früheren Ausgangsstand.

Stand 27.12.2026, 15:49 CH. Gemeinsamer Auftrag #5; Release-Draft #6. Repo öffentlich, private Referenzen separat. Kein weiterer Projektordner oder Paketname.

## Basis und Arbeitsstände
| Branch / PR | Commit | Befund | Status |
|---|---|---|---|
| main | 7d395df | ursprünglicher 0.1-Prototyp | älter |
| integration/0.5.0 / #6 | c507e7498d883fa9c84985547e60067b4f535dcd | öffentliche Version 0.4.0 integriert; Godot + CI | automatisiert getestet, nicht 0.5-abgenommen |
| baerau-visual-style / #1 | d8c7bba | Geometrie/Farben in Basis bereits enthalten; keine Wiederholung | funktional integriert, PR offen |
| neigbours-fc-game-design / #2 | 300b9c8 | ältere Designvision, Name inzwischen NEIGHBORS | nicht blind mergen |
| feature/3d-characters / #4 | 9ff3b9f | Phase 3, separate Vorgängerbasis, CI erfolgreich | Referenz, nicht integrieren als Ganzes |
| feature/story-integration-050 / #7 | 72c21fb | 47 Steps, Register, lokaler Textimport; unabhängige 6 Godot-Tests bestanden | automatisch getestet auf Feature-Branch, Merge offen |
| feature/characters-0.5.0 / #14 | b5273d0 | modulare Phase-3-Übernahme auf gemeinsamer Basis; generischer kombinierter Test grün | private Modelle/Studio/Gerät offen |
| feature/world-graphics / #15 | cc4a504 | Detailwelt, Sommerlicht, Wetter, LOD; kombinierter world_graphics-Test grün | Zielhardware/visuelle Abnahme offen |
| feature/project-lead-story-05 / #16 | 13aea45 (erster Commit) | Projektverträge, Storyerweiterung und validierter Textpack | Dokumentations-PR, nicht integriert |

## Aufgabenliste
| Bereich | Priorität | Issue / PR | Nächster konkreter Schritt |
|---|---|---|---|
| 1 Integration / QA | P0 | #8 / #6 | reproduzierbaren Save-Ladefehler beheben; vollständige CI; koordinierte Merge-Reihenfolge |
| 2 Figuren | P0 | #9 / #14 (statt #4) | Role-Guard, 12 NPC-/Adult-IDs, lokale Assets, Save/Load und zugängliche Teilnahme testen |
| 3 Welt | P1 | #10 / #15 | Missionen/Regionalkarte erhalten; Route, Kollision, sichtbare Landmarken; nicht #1 remergen |
| 4 Story | P0 | #11 / #7 | geprüften Loader übernehmen; Dot-Textpaket, Kapitelzuordnung, Kapitel 1 |
| 5 Gameplay | P1 | #12 / kein eigener PR bestätigt | 1v1/Turnier erhalten, ActivityResult-Vertrag, erste individuelle Aktivität |
| 6 UI / Audio | P1 | #13 / kein eigener PR bestätigt | isolierte UI/Audio-Module; Touch/PC, Dialog/Journal, lokale Musik |

Stand bedeutet Code-/Testnachweis, nicht laufende Codex-Agenten. Keine Geräteabnahme bestätigt. #7, #14, #15 und #16 sind unabhängig gegen die gleiche Basis gerichtet; **gemeinsamer Test nach Merge erforderlich**. Kritisch: BUG-001 Save-Schema.

Lokale Integrationsprobe #7 72c21fb + #14 b5273d0 + #15 cc4a504: konfliktfrei im temporären Checkout, 9 Python- und 8 Godot-Tests grün. Kein GitHub-Merge. Generic Characters-Test full roster=false; privates Atelier/Studio nicht geprüft. BUG-001 und Geräteabnahme weiterhin offen.
