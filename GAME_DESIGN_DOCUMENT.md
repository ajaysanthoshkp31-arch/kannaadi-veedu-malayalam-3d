# ഗെയിം ഡിസൈൻ രേഖ — കണ്ണാടി വീട് (Game Design Document)

## 1. Overview
**കണ്ണാടി വീട്** (*Kannaadi Veedu*) is an original 3D third-person Malayalam reality-show simulation game for Android landscape (1280×720). The player joins 19 autonomous AI contestants inside a luxury modern Kerala reality-show house for a **10-day season**. Every conversation, promise, betrayal, task win, nomination, and eviction vote reshapes the social graph and determines who survives to Day 10 and wins the trophy.

## 2. Core Pillars
1. **Living Social Memory**: Every contestant independently stores short-term, long-term, emotional, relationship, event, and strategic memories that persist across days and saves.
2. **Real Votes, Zero Rigging**: Every eviction is determined strictly by contestant votes. Players can be evicted if they lose the house's trust.
3. **100% Colloquial Malayalam**: Natural Kerala conversational Malayalam throughout UI, dialogue, tasks, announcements, memories, and subtitles.
4. **Always Third-Person 3D**: Smooth collision-safe `SpringArm3D` over-the-shoulder/behind-back perspective across all gameplay phases.

## 3. House Layout (13 Locations)
Central courtyard axis connecting all zones on a single seamless 46 m × 38 m floor plan with smooth `NavigationRegion3D` paths and open doorways:
1. **സ്വീകരണ മുറി (Living Room)** — Main sofa lounge, coffee table, central broadcast TV wall, rug, potted palms.
2. **അടുക്കള (Kitchen)** — L-shaped granite counter, stove, sink, refrigerator, shelves, food station (restores Hunger).
3. **ഭക്ഷണശാല (Dining Area)** — Long teak dining table with 8 chairs, serving dishes, pendant lights.
4. **കിടപ്പുമുറി A (Bedroom A)** — 4 beds with pillows & blankets, nightstands, wardrobes, teak flooring (restores Energy).
5. **കിടപ്പുമുറി B (Bedroom B)** — 4 beds, vanity desk, lamps, warm accent walls.
6. **കുളിമുറി (Bathroom)** — Tiled floor, shower stalls, mirror vanity, sinks (restores Hygiene).
7. **പൂന്തോട്ടം (Garden)** — Lush lawn, walkway pavers, flowerbeds, benches, tropical palm trees, pergola.
8. **നീന്തൽക്കുളം (Swimming Pool)** — Shimmering water shader surface, coping tiles, wooden deck, loungers, umbrellas.
9. **പ്രവർത്തന വേദി (Activity Area)** — Task arena mat, scoreboards, dumbbells/exercise mat, competition props (restores Fitness / runs Tasks).
10. **കൺഫെഷൻ മുറി (Confession Room)** — Soundproof glass-accented private booth, iconic plush chair, glowing LED ring, camera prop.
11. **പ്രധാന കവാടം (Main Entrance)** — Grand arched double doors, marble steps, backlit "കണ്ണാടി വീട്" arch sign.
12. **നാമനിർദ്ദേശ വേദി (Nomination Area)** — Semicircular podiums, dramatic spotlights, vote ballot screen.
13. **പുറത്താക്കൽ വേദി (Elimination Stage)** — Elevated stage, central spotlight, trophy pedestal (Finale).

## 4. 20 Contestant Personality & Relationship Model
- **14 Personality Traits (0–100)**: `confidence`, `intelligence`, `emotional_stability`, `anger`, `empathy`, `honesty`, `loyalty`, `competitiveness`, `social_intelligence`, `patience`, `trust`, `leadership`, `strategic_thinking`, `risk_tolerance`.
- **9 Competition Skills (0–100)**: `memory`, `intelligence`, `strength`, `stamina`, `observation`, `communication`, `coordination`, `problem_solving`, `strategy`.
- **6 Needs (0–100)**: `hunger`, `energy`, `hygiene`, `social`, `comfort`, `stress`.
- **6 Memory Categories**: `short_term`, `long_term`, `emotional`, `relationship`, `event`, `strategic`.
- **8 Directed Relationship Metrics (0–100)**: `friendship`, `trust`, `respect`, `jealousy`, `anger`, `fear`, `rivalry`, `loyalty`.

## 5. 10-Day Season Schedule
- **Day 1**: Introductions, explore the house, initial mingling.
- **Day 2**: Group bonding activity, early friction & kitchen duties.
- **Day 3**: Major Task #1 (**ഓർമ്മ പരീക്ഷ** — Memory Pattern Grid), winners gain respect & immunity edge discussion.
- **Day 4**: **Nomination #1 & Voting #1** -> Eviction #1 (deterministic contestant votes).
- **Day 5**: Post-eviction fallout, alliances shift, emotional confessionals.
- **Day 6**: Major Task #2 (**തുലന പോരാട്ടം** — Balance & Timing Endurance).
- **Day 7**: **Nomination #2 & Voting #2** -> Eviction #2.
- **Day 8**: Major Task #3 (**സൂക്ഷ്മത പരീക്ഷ** — House Observation Challenge), final alliance pushes.
- **Day 9**: **Nomination #3 & Voting #3** -> Eviction #3 (sets Finalists).
- **Day 10**: **ഗ്രാൻഡ് ഫിനാലെ** — Final participant jury voting -> **കണ്ണാടി വീട് വിജയി** announced!

## 6. Deterministic Voting & Tie-Break Rules
1. Only `active` (non-eliminated) contestants may nominate, be nominated, or vote.
2. No self-nominations and no self-votes.
3. AI nomination score = weighted combination of `anger`, `rivalry`, `jealousy`, low `trust`, low `friendship`, negative `emotional` memories (insults/betrayals), strategic threat (task wins + high leadership), minus `loyalty`/alliance protection.
4. Top 3 (or 2 if ≤4 remain) highest-nominated active contestants enter the eviction round.
5. Every eligible active contestant casts 1 eviction vote among the nominees (preferring non-self nominee with worst relationship + negative memory score).
6. Nominee with the **most votes** is evicted.
7. **Transparent Tie-Break**: If tied, a second-round tie-breaker vote is cast by all non-tied active contestants (excluding themselves); if still tied, the contestant with the lower average house `respect + friendship` across active non-tied peers is evicted, recorded transparently in the voting log.
8. **Day 10 Finale**: All 19 AI contestants (both finalists & evicted housemates acting as jury, excluding the candidate themselves) vote for the **Winner** based on respect, loyalty, friendship, task wins, and memory balance!

## 7. Interactive Controls (Android Landscape)
- Left virtual thumbstick: Smooth 3D movement relative to camera yaw.
- Right touch-drag region: Third-person camera orbit (yaw + clamped pitch).
- Context button (`സംസാരിക്കൂ` / `ഉപയോഗിക്കൂ`): Interact with nearby contestant or room station.
- HUD quick tabs: Day/Time/Location, Needs bars, Housemates (`മത്സരാർത്ഥികൾ`), Map/Tasks (`ചുമതല`), Pause/Settings (`സെറ്റിംഗുകൾ`).
