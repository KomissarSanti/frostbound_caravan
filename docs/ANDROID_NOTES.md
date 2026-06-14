# Android Notes

## Input

- Portrait layout first.
- Buttons should be easy to hit with one thumb.
- Avoid tiny building placement targets.
- Keep critical actions at the lower half of the screen.

## Performance

- Prefer 2D sprites and simple shaders.
- Animate weather with particles or layered textures, not expensive full-screen effects.
- Keep simulation turn-based for low battery usage.

## Export Checklist

- Godot Android export templates installed for `4.6.3.stable`.
- Android SDK installed at `..\work\android-sdk`.
- JDK 17 installed at `..\work\tools\jdk17\jdk-17.0.19+10`.
- Debug keystore created at `..\work\android\debug.keystore`.
- Export format: APK for testing, AAB for Play Store.

## Local Tooling

The project uses portable tools in the workspace:

- Godot: `..\work\tools\godot\Godot_v4.6.3-stable_win64.exe`
- JDK: `..\work\tools\jdk17\jdk-17.0.19+10`
- Android SDK: `..\work\android-sdk`
- Installed SDK packages: `platform-tools`, `platforms;android-36`, `build-tools;36.0.0`
- Debug keystore: `..\work\android\debug.keystore`

From PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\dev-env.ps1
powershell -ExecutionPolicy Bypass -File .\tools\open-godot.ps1
```

Or open Godot with the command wrapper:

```powershell
.\tools\open-godot.cmd
```

Build a debug APK without connecting a device:

```powershell
.\tools\build-android-debug.cmd
```

The APK output path is `builds\android\frostbound-caravan-debug.apk`.

The build script uses a direct Gradle template build because Godot 4.6 CLI currently reports an opaque Android preset validation error for this project before reaching Gradle. The script still uses Godot to export the `.pck`, then places it into the Android template assets, assembles the APK, signs it, and verifies the signature.

Verified output:

- APK: `builds\android\frostbound-caravan-debug.apk`
- Signature: APK Signature Scheme v2/v3 verified
- Payload: `assets/frostbound-caravan.pck`
- Native ABI: `arm64-v8a`

## Monetization Guardrails

- Do not sell survival resources directly.
- Safe options: premium, scenario packs, cosmetic engine skins, soundtrack/art pack.
- Rewarded ads should not decide whether people live or die.
