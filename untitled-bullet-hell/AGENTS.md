# Project instructions

- This is a Godot 4.7 boss-combat prototype. Keep changes focused on the single-arena scope unless asked otherwise.
- Keep all responses, instructions, code, and docs token-efficient; prefer concise wording without losing needed detail.
- Follow existing GDScript patterns. Update README/gameplay/roadmap docs when behavior or priorities change.
- Treat `docs/BOSS_ROSTER.md` as a proposal; prototype art is not production-ready.
- Keep sprites replaceable: gameplay loads PNGs from `assets/pixel/`; preserve filenames and canvas sizes. The generator must never overwrite active art.
- Validate gameplay/asset changes with `godot --headless --path . --script res://tools/visual_slice_smoke_test.gd` when Godot is available.
- Keep the sample generator separate from active assets.
