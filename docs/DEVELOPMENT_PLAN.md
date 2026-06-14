# Development Plan

## Product Pillar

Build a compact Android survival strategy game inspired by the emotional core of Frostpunk: scarce heat, hard leadership choices, and a community that survives one day at a time.

Working title: **Frostbound Caravan**.

## Target MVP

The MVP is a 10-day mobile scenario playable from start to finish in 10-15 minutes.

The player manages a mobile heat caravan crossing a frozen wasteland. Each day gives a few actions. Each night consumes resources. A major storm arrives on day 7. The player wins by reaching day 10 with the caravan still functional.

## Core Scope

- Engine: Godot 4.6.3
- Platform: Android first, Windows editor/dev second
- Format: 2D portrait mobile game
- Session length: 10-15 minutes for MVP
- Business model for prototype: no monetization

## Core Systems

1. Daily turn loop
   - Morning report.
   - 3 action points per day.
   - Player actions.
   - Optional event.
   - End day and resolve night.

2. Resources
   - Heat.
   - Food.
   - Materials.
   - Population.
   - Sick.
   - Hope.
   - Fear.
   - Engine integrity.

3. Player actions
   - Gather fuel.
   - Cook rations.
   - Repair engine.
   - Scout.
   - Care for sick.

4. Pressure events
   - Short moral choices.
   - Resource tradeoffs.
   - Persistent consequences.
   - Day 7 whiteout storm.

5. Win and loss
   - Win: survive through day 10.
   - Lose: hope reaches 0, fear reaches 100, engine fails, or population collapses.

## Milestones

### Milestone 0: Foundation

Status: mostly complete.

Goal: project can open in Godot and run the initial resource loop.

Tasks:

- Create Godot project.
- Add portable Godot/JDK/Android SDK tooling.
- Add main scene.
- Add basic game state.
- Add placeholder UI.
- Add Android setup notes.
- Verify Godot headless launch.

Done when:

- `project.godot` opens.
- `scenes/main.tscn` runs without script errors.
- Tool paths are documented.

### Milestone 1: Playable Prototype

Status: implemented as first pass.

Target: 1-2 working days.

Goal: the game is playable from day 1 to day 10 with clear feedback and no dead-end UI.

Tasks:

- Split game logic into smaller systems: resources, day resolver, actions.
- Add an event log.
- Add day transition panel.
- Add clear victory/defeat panel.
- Add storm warning on days 5 and 6.
- Add day 7 storm effects.
- Add basic balancing constants in one config file.
- Add simple automated smoke test for a full 10-day run.

Done when:

- A player can finish or lose a full run.
- Every action visibly changes state.
- End-of-run message explains why the outcome happened.

### Milestone 2: Mobile Interface

Status: implemented as first pass.

Target: 2-4 working days.

Goal: the game feels designed for a phone, not like a desktop debug panel.

Tasks:

- Redesign main screen for portrait layout.
- Move critical actions into large bottom buttons.
- Add resource chips with icons/placeholders.
- Add central heat engine visual.
- Add three ring states: warm, strained, frozen.
- Add touch-friendly spacing and font sizes.
- Add settings button with sound/fullscreen placeholders.
- Test at 1080x1920 and 720x1280.

Done when:

- All text fits on phone-sized viewports.
- No button is too small for touch.
- The player can understand danger without reading every number.

### Milestone 3: Event And Law Content

Status: implemented as first pass.

Target: 3-5 working days.

Goal: add the moral pressure that makes the game memorable.

Tasks:

- Create event data format.
- Add 12 starter event cards.
- Add 5 laws/edicts with persistent effects.
- Add event choice UI.
- Add consequence preview text.
- Add hidden delayed consequences for at least 3 events.
- Add event weighting by day and resource state.

Starter event themes:

- Children near the outer ring.
- Ration theft.
- Injured scout.
- Broken heat pipe.
- Funeral request.
- Extra work shift.
- Exile demand.
- Food cache dispute.
- Engine prayer circle.
- Sick ward overflow.
- Stranger at the caravan gate.
- Storm shelter priority.

Done when:

- A full run has at least 4 meaningful choices.
- Choices can help in the short term and hurt later.
- No choice is pure flavor.

### Milestone 4: Expedition System

Status: implemented as first pass.

Target: 2-3 working days.

Goal: make scouting feel like risk, not just a resource button.

Tasks:

- Add expedition panel.
- Add 3 route types: wreck, ice cave, abandoned camp.
- Add risk preview.
- Add return timer.
- Add outcomes: supplies, sickness, missing scouts, survivors found.
- Add route-specific event text.

Done when:

- Scout is a strategic decision.
- Expeditions can return after multiple days.
- The player can lose people through bad scouting.

### Milestone 5: Android Debug Build

Status: implemented for local debug APK build; physical device testing still pending.

Target: 1-2 working days.

Goal: produce and test the first APK.

Tasks:

- Create Godot Android export preset.
- Configure SDK path.
- Configure JDK path.
- Configure debug keystore.
- Export debug APK.
- Install through `adb`.
- Test on a physical Android device.
- Document device issues.

Done when:

- APK installs on Android.
- Portrait orientation works.
- Touch controls work.
- A full run can be played on device.

Current note:

- `Android Debug` preset exists.
- Build script exists at `tools\build-android-debug.cmd`.
- Project pack export succeeds.
- Debug APK export succeeds through the direct Gradle template build path.
- The APK is signed and contains `assets/frostbound-caravan.pck`.

### Milestone 6: Visual And Audio Slice

Target: 5-8 working days.

Goal: replace placeholder feel with a distinct identity.

Tasks:

- Define visual style guide.
- Add heat engine sprite/animation.
- Add background layers.
- Add snow/storm effect.
- Add resource icons.
- Add button states.
- Add 5-8 sound effects.
- Add ambient loop.
- Add basic screen shake/pulse for storm and engine damage.

Done when:

- The game has a recognizable first-screen look.
- Storm and heat states are visible.
- Audio gives feedback without becoming noisy.

### Milestone 7: Balancing And UX Pass

Target: 3-5 working days.

Goal: make the 10-day scenario tense but fair.

Tasks:

- Track resource deltas in the event log.
- Add simple telemetry counters in debug mode.
- Playtest 20 runs.
- Tune starting resources.
- Tune action rewards.
- Tune day 7 storm.
- Tune event consequences.
- Reduce confusing text.

Done when:

- New players can understand the loop in 2 minutes.
- Most runs reach day 5.
- Day 7 feels dangerous.
- Day 10 victory feels earned.

### Milestone 8: Vertical Slice

Target: 1-2 weeks after MVP.

Goal: create a small polished demo suitable for feedback.

Tasks:

- Add title screen.
- Add scenario intro.
- Add save/load for current run.
- Add pause/settings.
- Add final score screen.
- Add credits placeholder.
- Add 15-20 minutes of content.
- Export APK and share test build.

Done when:

- The game can be shown to testers without explanation.
- The APK has a complete beginning, middle, and end.
- Feedback can focus on fun, pacing, and theme rather than missing basics.

## Suggested Sprint Order

### Sprint 1: Make It Fully Playable

Priority:

- Day loop.
- Event log.
- Victory/defeat.
- Storm.
- Basic tests.

Avoid:

- Art polish.
- Monetization.
- Complex building systems.

### Sprint 2: Make It Mobile

Priority:

- Portrait UI.
- Touch buttons.
- Readable resource display.
- Central heat visual.

Avoid:

- Tiny map placement.
- Long paragraphs.
- Desktop-only controls.

### Sprint 3: Make It Hurt

Priority:

- Event cards.
- Laws.
- Delayed consequences.
- Better loss explanations.

Avoid:

- Random cruelty.
- Choices with obvious correct answers.

### Sprint 4: Make It Build

Priority:

- Export preset.
- Debug APK.
- Device testing.
- Fix Android-specific issues.

Avoid:

- Play Store polish before the debug APK is reliable.

## Immediate Next Tasks

1. Create an Android export preset.
2. Refactor `scripts/game_state.gd` into cleaner action and night-resolution methods.
3. Add event log UI.
4. Add day 7 storm warning states.
5. Add first 6 event cards.
6. Run the game in Godot editor and fix first-screen layout.

## Technical Risks

- Godot Android export path configuration may need manual editor setup.
- Current UI is placeholder and may not scale cleanly to all Android screens.
- Current game state is hardcoded; content should move into data resources soon.
- Balance can feel arbitrary until event log and consequence explanations are added.

## Design Risks

- The game can become too numeric.
- Moral choices can feel fake if consequences are too shallow.
- A Frostpunk-like mood must not become a Frostpunk clone.
- The mobile version must stay session-friendly.

## Definition Of MVP Done

The MVP is done when:

- The player can complete a full 10-day run.
- The game has at least 12 event cards.
- The day 7 storm changes strategy.
- The UI works in portrait on Android.
- A debug APK installs and runs on a physical device.
- The project has enough docs for another developer to continue.
