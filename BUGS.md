# Fehlerliste / Integrationsrisiken
Stand für [PR #17](docs/review/integration-050/README.md) am Spielcommit 084b641. Die Befunde beschreiben jeweils den Ausgangspunkt.

| ID | Prio | Nachweis | Lösung / Issue | Status |
|---|---|---|---|---|
| BUG-001 | P0 | c507e74: gültiges aber unvollständiges v2-JSON mit summer.wallet/step/objects wird akzeptiert, dann SCRIPT ERROR: fehlendes selected (life_game.gd:627). | volle Schema-/Indexvalidierung, Fallback, Original erhalten, Test #8 | Regression bestanden in 084b641 |
| BUG-002 | P0 | Legacy V1 Migration prüft mission/Ruf/skills, summer.step bleibt default; zwei Fortschrittsvariablen. Keine bestätigte Migration für vollständige Story. | gemeinsamer Save-Vertrag, Replay/Backup #8/#11 | V1-Nebenreihe übernommen, Kampagne ab M01, beide Pfade getestet |
| BUG-003 | P0 | #4: unbekannte GLB/Profile playable:true default möglich. #14 gezielte Übernahme muss explizite Rolle bei Picker/Spawn/Restore belegen. | #9, sechs Erwachsene & sechs NPC | Rollenprüfung und fiktiver Kader bestanden, private Modelle offen |
| BUG-004 | P0 | Public CI sauber, aber lokaler Export all_resources/world/*.json kann private ignorierte Dateien enthalten. | private user://, Clean-Checkout/Leak-Scan #8/#9 | Filter und Clean-Build-Prüfung in 084b641 |
| BUG-005 | P1 | Standard CI führt nur Kartentests/Import/Start/Export aus; nicht spezifische Game-Scripts. | CI story_registry, chapter_one, smoke, recovery, route, summer, characters (nach Merge) #8 | 14 isolierte Godot-Tests plus Python in #17 |
| BUG-006 | P1 | M04 Balltraining integriert, M05–M27 teils vereinfacht; N03 nur Meldevariante, Uhr manuell, andere Nacht-IDs reserviert. | #11/#12, echte Ereignisse und idempotente Wiederholung | Soll/Ist-Lücke |
| BUG-007 | P1 | fehlender Projektsymbol-Asset/ADB-Warnung laut #7/#14 Export. | #8, separates Geräteprotokoll | Icon korrigiert, Gerät offen |
| BUG-008 | P1 | Routen/Navigation, Rollstuhlzugang, Häuser und echte Displaygrössen unvollständig geprüft. | #9/#10/#13 | Gerät/Visual offen |

Keine Schliessung ohne Testnachweis am integrierten Commit.
