. "$PSScriptRoot\dev-env.ps1"

$env:GODOT_ANDROID_KEYSTORE_DEBUG_PATH = Join-Path (Resolve-Path (Join-Path $PSScriptRoot '..\..')) 'work\android\debug.keystore'
$env:GODOT_ANDROID_KEYSTORE_DEBUG_USER = 'androiddebugkey'
$env:GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD = 'android'

$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$Godot = Join-Path (Resolve-Path (Join-Path $PSScriptRoot '..\..\work\tools\godot')) 'Godot_v4.6.3-stable_win64.exe'
$OutputDir = Join-Path $ProjectRoot 'builds\android'
$OutputApk = Join-Path $OutputDir 'frostbound-caravan-debug.apk'
$OutputPack = Join-Path $OutputDir 'frostbound-caravan.pck'
$AndroidBuild = Join-Path $ProjectRoot 'android\build'
$AndroidAssets = Join-Path $AndroidBuild 'src\main\assets'
$Gradle = Join-Path $AndroidBuild 'gradlew.bat'
$BuiltApk = Join-Path $AndroidBuild 'build\outputs\apk\standard\debug\android_debug.apk'
$DebugKeystore = Join-Path (Resolve-Path (Join-Path $PSScriptRoot '..\..')) 'work\android\debug.keystore'
$BuildToolsRoot = Join-Path $env:ANDROID_HOME 'build-tools'
$ApkSigner = Get-ChildItem -Path $BuildToolsRoot -Filter apksigner.bat -Recurse |
    Sort-Object FullName -Descending |
    Select-Object -First 1 -ExpandProperty FullName

New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

& $Godot --headless --path $ProjectRoot --export-pack "Android Debug" $OutputPack
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

if (-not (Test-Path -LiteralPath $Gradle)) {
    & $Godot --headless --path $ProjectRoot --install-android-build-template --export-pack "Android Debug" $OutputPack
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

New-Item -ItemType Directory -Force -Path $AndroidAssets | Out-Null
Copy-Item -Force -LiteralPath $OutputPack -Destination (Join-Path $AndroidAssets 'frostbound-caravan.pck')

$GradleArgs = @(
    '-p', $AndroidBuild,
    'assembleDebug',
    '-Pexport_package_name=com.frostbound.caravan',
    '-Pexport_version_code=1',
    '-Pexport_version_name=0.1.0',
    '-Pexport_version_min_sdk=24',
    '-Pexport_version_target_sdk=36',
    '-Pexport_enabled_abis=arm64-v8a',
    "-Pdebug_keystore_file=$DebugKeystore",
    '-Pdebug_keystore_password=android',
    '-Pdebug_keystore_alias=androiddebugkey'
)

& $Gradle @GradleArgs
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Copy-Item -Force -LiteralPath $BuiltApk -Destination $OutputApk

& $ApkSigner sign --ks $DebugKeystore --ks-pass pass:android --ks-key-alias androiddebugkey --key-pass pass:android $OutputApk
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

& $ApkSigner verify --verbose $OutputApk
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

Write-Host "APK exported to $OutputApk"
