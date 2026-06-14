# Frostbound Caravan

Mobile-first 2D survival colony game for Android.

Working concept: the player leads a heat-powered caravan through a frozen wasteland. Each day is a short resource-management turn: assign limited people, preserve heat and food, handle moral events, and prepare for storms.

## Project Direction

- Engine target: Godot 4
- Platform target: Android
- Camera/UI: portrait-first, touch-first
- Prototype scope: 10 in-game days, one city/caravan screen, basic resource loop, events, one storm

## Current Status

This repository contains:

- Godot project skeleton
- Playable 10-day resource loop in `scenes/main.tscn`
- Event choices, laws, expeditions, storm pressure, victory/defeat states
- Mobile portrait UI with a drawn heat engine display
- Game design and development plan in `docs/`

Godot is not installed in the current PATH, so Android export was not configured yet.
Portable Godot/JDK/Android SDK tools are available under `C:\develop_mobile\work`.

## Open In Godot

1. Install Godot 4.x.
2. Open this folder as an existing project.
3. Run `scenes/main.tscn`.

Or from this folder:

```powershell
.\tools\open-godot.cmd
```

## Android Export Setup

After Godot is installed:

1. Install Godot Android export templates.
2. Install Android Studio or Android command-line tools.
3. Configure Godot Editor Settings for Android SDK, JDK, and debug keystore.
4. Add an Android export preset.

The project includes an `Android Debug` export preset and `tools\build-android-debug.cmd`.
The build script creates a debug APK through the installed Android Gradle template, signs it with the local debug keystore, and verifies the signature.

Build command:

```powershell
.\tools\build-android-debug.cmd
```

Debug APK:

```text
builds\android\frostbound-caravan-debug.apk
```
