# കണ്ണാടി വീട് (Kannaadi Veedu) — Project Rules (AGENTS.md)

For any game-development task, load the `router` skill first (`.agents/skills/router/SKILL.md`) and follow the skill it points to.

## Identity & Branding
- Original title: **കണ്ണാടി വീട്** (*Kannaadi Veedu* — Malayalam Reality House).
- Zero copyrighted TV branding, logos, themes, or audio recordings.
- Android package ID: `in.kannaadiveedu.realityhouse`.

## Non-Negotiable Architecture Rules
1. **Engine**: Godot 4.7.2-stable, GDScript 2.0, Mobile renderer (with Compatibility fallback).
2. **Platform**: Android landscape only, 1280×720 baseline (`canvas_items` stretch, `expand` aspect).
3. **100% Malayalam Player-Facing UI**: Every menu, label, button, subtitle, prompt, notification, task description, voting screen, memory log, and winner announcement MUST be in natural colloquial Malayalam using bundled `NotoSansMalayalam-Regular.ttf` / `NotoSansMalayalam-Bold.ttf`. Code identifiers and docs remain in English.
4. **Third-Person Camera Only**: Never switch gameplay to first-person POV. Always use `SpringArm3D` third-person framing with smooth exponential damping (`1 - exp(-rate * dt)`) and collision avoidance.
5. **20 Unique Contestants**: 1 player + 19 AI. Distinct names, ages, genders, hometowns, 14-trait personalities, 9 skills, facial structure, skin tone, hair style/color, body proportions, clothing style, walking style, and voice profile.
6. **Persistent Memory & Relationships**: All 6 memory categories and the 20×20 directed relationship matrix (8 metrics) persist across all 10 days and across save/load. Never reset memory on new day.
7. **Deterministic Participant-Vote Eviction**: NO random elimination, NO hidden developer manipulation, NO popularity override, NO secret player protection. The player CAN be eliminated. Tie-breaking uses an explicit transparent additional participant vote.
8. **Offline-First**: Core AI, dialogue, memory, tasks, voting, audio, and save/load must work completely offline with zero paid external API dependency.
9. **Atomic Versioned Saves**: Save plain data dicts (no live node refs) as JSON with integer `version`, temp-file write + `.bak` backup + corruption recovery.
10. **Continuous Verification**: After every major feature, run headless Godot verification (`tests/test_runner.gd`), verify zero `SCRIPT ERROR` / `ERROR:` lines, and track all issues in `BUG_REPORT.md`. Never claim a feature works or an APK is ready without running it.

## Coding Conventions
- Use explicit GDScript 2.0 static typing (`var x: int = 0`, `func foo() -> void:`).
- Use `autoload` singletons cleanly (`GameState`, `ContestantRegistry`, `MemorySystem`, `RelationshipSystem`, `DialogueEngine`, `SeasonManager`, `VotingEngine`, `TaskEngine`, `SaveManager`, `AudioManager`).
- Avoid `assert()` in headless tests (which stalls before `quit()`); count failures explicitly and exit `quit(1 if failed > 0 else 0)`.
- Check all `.tscn` / resource paths after edits and test both `main_scene` and full season simulation.
