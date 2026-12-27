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


## NEIGHBORS 0.5.0 – Shared development

- Read GitHub issue #5 before starting. One Godot project under game/. Check the integration status and base SHA first. The branch name alone does not prove that 0.4.0 has been imported.
- Integration owns shared entry points, save schema, package identity and exports. Coordinate changes to shared files in #5. Use stable character, mission and location IDs across systems.
- After the baseline is posted, branch from integration/0.5.0 and submit focused PRs back to it referencing #5. Preserve existing work. Only the integrated release PR targets main.
- Use fictional fixtures. Keep personal profiles, reference photos, identifiable models, private archives, music recordings and local saves out of public Git history and CI artifacts.
- Report tested, simulated, blocked and outstanding features separately. Never treat a separate demo or APK as an integrated build.
