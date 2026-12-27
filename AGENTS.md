# Codex project rules

- Build an original third-person open-world game, not a reproduction of GTA IV. Do not use its assets, story, characters, audio, map or UI.
- Engine Godot 4.8 stable / GDScript; mobile GL compatibility first. Keep game offline and free of tracking.
- Keep scenes, gameplay, map import and Android export separate. Preserve all geodata credits and licenses.
- Test every change with Python tests and headless Godot import/start; report real device tests separately.
- No release signing keys, API tokens, raw address registry records, OSM user data or large raw downloads in git.
- Work in branches, small commits, PR with tests and limitations. Never overwrite main by force.
- For new geodata areas obtain user approval before importing. For Bärau the user approved the specified centre.
- Do not upload or publish APKs to Google Play without explicit request.
- Full brief: docs/CODEX-AUFTRAG.md. Geodata: docs/GEODATEN.md.
