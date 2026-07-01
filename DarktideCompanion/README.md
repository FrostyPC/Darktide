# Darktide Companion

An all-in-one companion mod for **Warhammer 40,000: Darktide**, built on the
[Darktide Mod Framework (DMF)](https://github.com/Darktide-Mod-Framework/Darktide-Mod-Framework).
It bundles four feature areas that ship and update together as a single mod:

1. **Combat Meter** - a real-time damage/kill meter overlay (WoW-style raid meter, adapted for
   Darktide) plus an end-of-mission MVP report with coaching tips.
2. **Build Importer** - paste a link from a supported online build planner and apply that build
   (talents + gear) to your character with one click.
3. **Connect to The Omnissiah** - bring-your-own-key AI coaching and build suggestions.
4. **Field Assistance** - opt-in FullAuto-style firing, companion/bot priorities, minigame
   hacking helpers, servo-skull commands, and Havoc/Raid callouts.

> This mod was assembled by combining ideas from several existing, popular community mods
> (Scoreboard, Scoreboard II, DPS Meter, CombatStats, Numeric UI, Damage Numbers, the
> Gameslantern build-import mod, FullAuto, BetterBots, NoBrainer, StickyFingers, Auto Mark,
> Havoc Auspex, and Controlled Chaos) into a single package, plus new features on top. See
> [Credits / prior art](#credits--prior-art) below.

## Installation

DarktideCompanion is a normal `mods/` folder mod built on top of the **Darktide Mod Framework
(DMF)**. It cannot include or replace DMF itself: DMF is what patches the game's Lua environment
to expose the `new_mod()` / `mod:hook()` API this (and every other) mod is written against, and
the **Darktide Mod Loader** is what patches the game's own startup process to look inside `mods/`
at all. Those two are loaded by the game *before* any regular mod's code ever runs, so there is no
way for a `mods/`-folder mod (this one included) to bundle or bypass them - every Darktide mod
that uses the standard modding API has this same requirement.

1. Install the [Darktide Mod Loader](https://www.nexusmods.com/warhammer40kdarktide/mods/19) -
   follow its page instructions exactly; it installs files into your game folder, not `mods/`.
2. Install the [Darktide Mod Framework](https://www.nexusmods.com/warhammer40kdarktide/mods/8)
   into `mods/`.
3. Copy the `DarktideCompanion` folder into your `<Darktide install>/mods/` directory.
4. Add `DarktideCompanion` to your `mods/mod_load_order.txt`, below `DarktideModFramework`.
5. Launch the game. Options for both features are under **Mod Options -> Darktide Companion**.

If you already have any other DMF-based mod installed and working, steps 1-2 are already done.

## Features

### Connect to The Omnissiah

Bring your own API key for a chat-completion AI provider of your choice - Anthropic Claude,
OpenAI/ChatGPT, DeepSeek, or any other OpenAI-compatible endpoint (self-hosted models, proxies,
etc. via the "Custom" option) - and get advanced, personalized feedback and build help. **No
matter which provider you connect, replies are always presented in-mod as coming from a single
consistent voice: "The Omnissiah."** The underlying provider is just plumbing; you never see which
company/model actually answered.

- Open it with `F10`, or the **Ask the Omnissiah** button on the loadout/character screen.
- First time, click **Rite of Connection** to pick a provider (Mod Options) and paste your API
  key - full step-by-step instructions for getting a key from each provider are shown right in
  that panel (also copied into this README below). Your key is stored locally by DMF's own
  settings system and is sent only to the provider you selected, exactly like any other app using
  that provider's API.
- **Mission Feedback**: sends your real Combat Meter stats (damage, %-of-team, kills,
  weakspot/crit hits, damage taken, downs and what caused them, revives, squad rank) to the
  Omnissiah for advanced, Darktide-specific coaching - not generic advice.
- **Suggest Build**: describe what you want (e.g. "a tanky ogryn build for high intensity
  missions") and the Omnissiah proposes a full talent + gear build. Click **Apply Build** to run
  it straight through the same talent-reset-and-apply / gear-matching pipeline as the Build
  Importer feature (see below) - no manual copying.
- Optionally auto-opens after a mission if you've already configured a key (**Mod Options ->
  Darktide Companion -> Connect to The Omnissiah -> Auto-offer feedback after missions**).

**Getting an API key:**
- **Claude (Anthropic)**: sign in at `console.anthropic.com`, open "API Keys", create a new key
  (starts with `sk-ant-...`).
- **ChatGPT (OpenAI)**: sign in at `platform.openai.com/api-keys`, create a new secret key
  (starts with `sk-...`).
- **DeepSeek**: sign in at `platform.deepseek.com`, open "API Keys", create a new key.
- **Custom**: any OpenAI-compatible endpoint - fill in both the endpoint URL and your key.

Note: most providers bill per API call based on your own account/usage; check their pricing.
This mod does not add any cost on top of what the provider itself charges, and never proxies your
key or requests through any third-party server of ours.

### Combat Meter

- **Live overlay** (bottom-right of the HUD by default, toggle with `F7`): shows each party
  member's rank, total damage, kill count, and **% of total team damage** for the current mission,
  updated in real time. The damage bar shifts color toward green the more of a player's damage
  has landed on specials/elites/bosses, so you can tell at a glance who is "carrying" vs. farming
  trash.
- **Threat-aware credit**: damage and kills are scored using the game's own per-enemy
  `challenge_rating` value (the same field Fatshark uses to budget spawns/difficulty) so that
  killing a monstrosity or elite is worth meaningfully more than killing a poxwalker - not just a
  flat "kill count". A poxwalker kill is worth ~1x credit; heavy elites/disablers ~1.5-2.5x;
  true bosses (daemonhost, beast of nurgle, plague ogryn, chaos spawn, twins, ...) ~4-5.5x.
- **End-of-mission report** (auto-opens when the mission ends, or press `F8` any time): full
  breakdown per player - damage, % of team damage, kills, damage taken, downs, revives, and an
  overall score - with the match **MVP** and the player who **needs to pick it up** both
  highlighted.
- **Coaching tips**: a short, personalized list for *your* performance only (never calls out
  teammates by name in-UI), for example:
  - Explicit standing: "You finished #2 of 4 in the squad this run."
  - Low damage / low special-target damage relative to the team average.
  - Took a lot of damage, or blocked very few attacks.
  - Downed multiple times, including **which specific enemy type kept downing you** (a
    "death recap"-style breakdown, inspired by CombatStats' buff/damage breakdown approach).
  - Revived/rescued fewer teammates than average.
  - MVP callout, or a generic "solid run" if nothing stands out.
- **Awards**: alongside the MVP, per-category "awards" are handed out each mission (Sharpshooter,
  Executioner, Specialist Hunter, Giant Slayer, Guardian Angel, Shield Wall, Punching Bag, Glass
  Cannon) so more than one player gets a moment even if they didn't have the top overall score.
- **Mission History**: every mission's summary (per-player damage/kills/score, MVP, duration) is
  logged locally and browsable from the report screen's **History** button - the last 20 missions
  are kept, so you can track trends across a session instead of only ever seeing the latest run.

All tracking hooks (`AttackReportManager.add_attack_result`, `MinionDeathManager.rpc_minion_set_dead`,
`WeaponSystem.rpc_player_blocked_attack`, `PlayerHuskHealthExtension.fixed_update`,
`PlayerCharacterStateKnockedDown.on_enter`, `PlayerInteracteeExtension.stopped`) are additive
(`mod:hook` / `mod:hook_safe`) and never alter game behavior - this is a pure observer, not a
gameplay mod.

### Build Importer

Lets you paste a build link from a supported build-planner site and apply it directly to your
currently-selected character:

1. Open the importer (press `F9`, or use the **Import Build** button added to the loadout/character
   screen).
2. Paste a build URL (currently: `darktide.gameslantern.com/build/...`).
3. Click **Import**. The mod will:
   - **Reset your talent tree(s) to empty** (refunding all points), then apply every talent node
     from the imported build.
   - Look through your **owned** gear for the closest match to each weapon/curio in the build
     (matched by weapon template, then rarity/perk/blessing overlap) and equip whatever it finds.
4. You'll get a summary: which slots were equipped, and which were skipped because you don't own
   a matching item.

**Hard limitations (by design):**

- **Only equips gear you already own.** There is no supported way for a mod to fabricate a
  specific perk/blessing roll on demand - if your account doesn't have a matching weapon, that
  slot is skipped and reported, not silently ignored or replaced with something wrong.
- **Site support is best-effort.** Only `darktide.gameslantern.com` is wired up out of the box.
  There's no official, stable "export API" for third-party build planners, so parsing
  (`build_importer/modules/build_parser.lua`) matches the site's current JSON shape as of when
  this was written. If the site changes its format, only `build_parser.lua` needs updating - add
  a new `parse_<site>` function and a matching entry in `build_fetcher.PROVIDERS` to support
  additional sites.
- Network requests use the game's own `Managers.backend:url_request`, the same low-level entry
  point Darktide itself uses for arbitrary outbound HTTP calls - no extra sockets/HTTP library
  required, but it is still subject to the game's networking stack and any platform restrictions.

### Field Assistance

This is the catch-all section for the gameplay helper mods from the important Nexus list. Every
assist is **off by default where it changes gameplay** and lives under **Mod Options -> Darktide
Companion -> Field Assistance**.

- **Full-auto firing assist** (`F11` toggle): queues repeated primary attacks while you hold fire,
  inspired by FullAuto. Darktide weapon behavior is partly server-authoritative, so this uses the
  local action queue where available rather than pretending to rewrite weapon fire modes.
- **Companion/bot assistance**: a BetterBots-style priority layer for reviving downed players,
  using medicae, focusing marked targets, and routing Skitarii servo-skull utility where the
  current game state exposes a local command endpoint.
- **Servo-skull objective hack** (`F12`): one key to command a valid companion/servo-skull hack
  target, inspired by Auto Mark's servo-skull data interrogation flow.
- **Minigame assistance**: NoBrainer / StickyFingers-inspired objective helpers that detect active
  hacking minigame views and submit known local solution state when the view exposes it. The same
  section has an auto-enter toggle for hacking minigames.
- **Havoc/Raid assistance** (`F6`): Havoc Auspex / Controlled Chaos-inspired assignment summaries,
  modifier callouts, and party broadcast plumbing for high-end runs.

The module is intentionally defensive: if a Fatshark patch renames a manager/view/function, the
feature reports that the local endpoint is unavailable rather than crashing the whole companion
mod. That gives us a clean place to tighten exact hooks as we test in-game.

## Repository layout

```
DarktideCompanion/
  DarktideCompanion.mod                  - DMF mod manifest
  scripts/mods/DarktideCompanion/
    DarktideCompanion.lua                - shared lifecycle dispatcher (see below)
    DarktideCompanion_data.lua            - merges each feature's options widgets
    DarktideCompanion_localization.lua    - merges each feature's localization table
    combat_meter/
      combat_meter.lua                    - feature entry: HUD/view registration, EndView hook
      combat_meter_data.lua               - options widgets (prefixed combat_meter_*)
      combat_meter_localization.lua
      modules/
        stat_tracker.lua                  - per-player stat hooks + threat-weighted scoring input
        mvp_scoring.lua                   - normalized scoring, MVP/low-scorer, tip generation
        awards.lua                        - per-category award winners (Sharpshooter, etc.)
        mission_history.lua               - persisted rolling log of past mission summaries
      hud/
        hud_element_combat_meter*.lua     - live overlay widget (terminal-styled)
      views/
        combat_report_view*.lua           - end-of-mission report screen (terminal-styled)
        mission_history_view*.lua         - browsable mission history screen (terminal-styled)
    build_importer/
      build_importer.lua                  - feature entry: view registration, inventory button
      build_importer_data.lua             - options widgets (prefixed build_importer_*)
      build_importer_localization.lua
      modules/
        build_fetcher.lua                 - URL -> provider detection -> JSON fetch
        build_parser.lua                  - provider JSON -> canonical build table
        build_applier.lua                 - talent reset+apply, gear matching+equip
      views/
        build_importer_view*.lua          - paste-URL / Import / Close dialog (terminal-styled)
    omnissiah_link/
      omnissiah_link.lua                  - feature entry: view registration, inventory button
      omnissiah_link_data.lua             - options widgets (prefixed omnissiah_*)
      omnissiah_link_localization.lua     - includes full API-key setup instructions
      modules/
        ai_client.lua                     - provider-agnostic HTTP client (Claude/OpenAI/DeepSeek/custom)
        prompt_builder.lua                - builds feedback/build-suggestion prompts, parses build JSON
      views/
        omnissiah_view*.lua               - chat-style feedback/build UI + "Rite of Connection" setup
    field_assistance/
      field_assistance.lua                - feature entry: full-auto, companion, minigame, Havoc helpers
      field_assistance_data.lua           - options widgets (prefixed field_assistance_*)
      field_assistance_localization.lua
      modules/
        full_auto.lua                     - repeated local action-queue firing assist
        companion_director.lua            - revive/medicae/target/servo-skull command priority layer
        minigame_assist.lua               - objective minigame auto-start / submit hooks
        havoc_assist.lua                  - Havoc/Raid assignment summaries and party broadcast
```

### Why one mega-mod instead of two?

All features are packaged as **feature modules** under a single DMF mod entry (one `.mod`
manifest, one options page) rather than two separate mods, so they install, update and toggle
together. Each feature module is otherwise self-contained (own localization/options file, own
`modules/`/`views/`/`hud/` subfolders) - hooks are additive and registered directly from each
feature file, but the few *shared* DMF lifecycle callbacks (`mod.update`,
`mod.on_game_state_changed`, etc.) live only in `DarktideCompanion.lua`, which dispatches into
every feature module that defines a matching function. Option/keybind setting ids are prefixed
per feature (`combat_meter_*`, `build_importer_*`) to avoid collisions on the shared mod object.
Adding another feature later means: new subfolder, own `<feature>.lua` /`_data.lua`/`_localization.lua`,
then one line each in `DarktideCompanion.lua`'s `features` table and the two merge files.

## Credits / prior art

This mod's design borrows ideas (not code, beyond the framework/API patterns any DMF mod must
use) from several existing community mods for Darktide, credited here per Nexus Mods' community
guidelines:

- **[Scoreboard](https://www.nexusmods.com/warhammer40kdarktide/mods/22)** and
  **[Scoreboard II](https://www.nexusmods.com/warhammer40kdarktide/mods/872)** by grasmann /
  Ovenproof et al. - end-of-mission stat breakdown and tactical-overlay HUD injection pattern.
- **[DPS Meter](https://www.nexusmods.com/warhammer40kdarktide/mods/466)** - real-time
  damage-per-second tracking concept.
- **[CombatStats](https://www.nexusmods.com/warhammer40kdarktide/mods/661)** - comprehensive
  damage-breakdown/buff-uptime analytics; inspired the "which enemy keeps downing you"
  death-recap-style tip.
- **[Numeric UI](https://www.nexusmods.com/warhammer40kdarktide/mods/14)** /
  **[Damage Numbers](https://www.nexusmods.com/warhammer40kdarktide/mods/621)** - general
  philosophy of surfacing more numeric feedback to help players understand their own performance.
- **[Import builds from Gameslantern directly into a loadout](https://www.nexusmods.com/warhammer40kdarktide/mods/882)**
  - direct inspiration for the Build Importer feature.
- **[FullAuto](https://www.nexusmods.com/warhammer40kdarktide/mods/87)** - inspired the
  full-auto firing assist.
- **[BetterBots](https://www.nexusmods.com/warhammer40kdarktide/mods/745)** - inspired companion
  priorities for revives, medicae, abilities, grenades, and target response.
- **[NoBrainer](https://www.nexusmods.com/warhammer40kdarktide/mods/896)**,
  **[StickyFingers](https://www.nexusmods.com/warhammer40kdarktide/mods/518)**, and
  **[Decode Minigame Solver](https://www.nexusmods.com/warhammer40kdarktide/mods/426)** -
  inspired minigame auto-enter / solve helpers.
- **[Auto Mark](https://www.nexusmods.com/warhammer40kdarktide/mods/736)** - inspired
  target-marking and Skitarii servo-skull hacking commands.
- **[Havoc Auspex](https://www.nexusmods.com/warhammer40kdarktide/mods/926)** and
  **[Controlled Chaos](https://www.nexusmods.com/warhammer40kdarktide/mods/953)** - inspired
  Havoc/Raid assignment callouts, modifier summaries, and high-difficulty planning helpers.
- **[VT2 Scoreboard](https://www.nexusmods.com/warhammer40kdarktide/mods/887)** - inspired the
  compact, columnar end-of-round stat layout.
- **[Scoreboard II](https://www.nexusmods.com/warhammer40kdarktide/mods/872)** - inspired the
  Awards feature and the "browsable recent history" concept behind Mission History.
- **[Darktide Mod Framework](https://github.com/Darktide-Mod-Framework/Darktide-Mod-Framework)**
  and **[Power DI](https://github.com/OvenProofMars/Power_DI)** - underlying modding framework and
  reference patterns for hooking game systems safely.

## Known limitations / disclaimers

- This is a fan-made mod, not affiliated with Fatshark. Use mods at your own risk and in
  accordance with Fatshark's modding policy.
- The Combat Meter's scoring weights are a simple, transparent heuristic (see
  `modules/mvp_scoring.lua`) meant to encourage well-rounded play (offense, target prioritization,
  survivability, team support) - it is not an official or perfectly "fair" ranking, just a
  starting point for friendly comparison and self-improvement.
- The Build Importer cannot craft or grant items; it can only equip what you already own.
