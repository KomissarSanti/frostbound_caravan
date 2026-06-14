$WorkspaceRoot = Resolve-Path (Join-Path $PSScriptRoot '..\..')

$env:JAVA_HOME = Join-Path $WorkspaceRoot 'work\tools\jdk17\jdk-17.0.19+10'
$env:ANDROID_HOME = Join-Path $WorkspaceRoot 'work\android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME

$GodotDir = Join-Path $WorkspaceRoot 'work\tools\godot'
$AndroidTools = Join-Path $env:ANDROID_HOME 'cmdline-tools\latest\bin'
$PlatformTools = Join-Path $env:ANDROID_HOME 'platform-tools'

$env:PATH = "$env:JAVA_HOME\bin;$AndroidTools;$PlatformTools;$GodotDir;$env:PATH"

Write-Host "JAVA_HOME=$env:JAVA_HOME"
Write-Host "ANDROID_HOME=$env:ANDROID_HOME"
Write-Host "Godot=$GodotDir"

