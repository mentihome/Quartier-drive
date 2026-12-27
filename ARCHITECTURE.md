# Architektur und Zuständigkeiten (0.5.0, Projektvertrag)
Ein project.godot unter game/, gemeinsame App-ID, Basis c507e74, nur Integrator führt PRs nach integration/0.5.0 zusammen. Vorschläge unten sind Verträge zur Abstimmung, keine bereits implementierten APIs.

| Bereich | Eigentümer | Grenze |
|---|---|---|
| main.gd, world/main.tscn, project.godot, export_presets, CI, save_service.gd | Codex 1 | Änderungen nur koordiniert; ein Save, eine App-ID, ein Entry Point |
| neighbor_avatar.gd / Figurenmodule, Studio, tools/characters | Codex 2 | bestehende IDs adult0–5/child0–5; Rolle getrennt vom Modell; keine privaten Profile |
| neighborhood.gd, Weltmodule | Codex 3 | stabile Ziele/Item-IDs, Geodaten erhalten; keine parallele NPC- oder Save-Logik |
| story_registry.gd, MISSION_REGISTRY.json, Dialoge / Missionsmodule | Codex 4; kreative Texte Dot | #7 enthält bestehenden Loader; stepIndex-Vertrag, keine neue Kasse |
| football.gd, activities.gd; neue ActivityModule | Codex 5 | ein gemeinsamer ActivityResult, Inventar/Wirtschaft über vorhandene Logik |
| local_map.gd, isolierte UI-/Audio-Szenen | Codex 6 | UI zeigt gemeinsame Zustände; keine zweite Eingabe-/Roster-Logik |

**Shared files:** life_game.gd und summer.gd haben gemischte Verantwortung; jede Änderung mit Integrator und betroffenen Bereichen abstimmen. Story-Loader #7 nutzt absolute Steps (47), gespeicherte Wahl-Keys, Aktions-/Ziel-IDs; neue Schritte erst nach koordinierter Migration. Nicht versehentlich Legacy mission und summer.step als zwei unabhängige Fortschritte erweitern. Aktuelles v2-JSON ist unzureichend validiert (BUG-001). Bestehende Saves erhalten; fehlerhafte Daten sauber behandeln.

**Event-Vertrag (vorgeschlagen, noch nicht implementiert):** stabile event_id, actor_id (nur zugelassene Rollen), mission_id / activity_id, action, target, outcome; Vergütung im gemeinsamen Ledger genau einmal. Weltobjekte müssen stabile IDs besitzen; historische Items/Location-Indices erst nach Migration umbenennen. Vor Änderungen an öffentlichen Datenregistern Schema verabreden.

**Private Daten:** lokale runtime user://-Verzeichnisse, nicht res:// im öffentlichen Export. CI aus sauberem Checkout, Leak-Scan. Rohbilder, persönliche Zuordnungen, lokale Musik, Modelle, Savefiles, Schlüssel und lokale APKs nicht public. Nur generische Fixtures. Keine neuen Karten ohne Zustimmung.

**Review:** GitHub Issue #5, Bereichsissue, exakter Base-/Head-SHA, focused PR ohne fremde Dateien. Nach jedem Merge Tests; nur #6 darf Release-Kontext gegen main bilden. Keine Behauptung aktiver Agenten nur wegen Issue.
