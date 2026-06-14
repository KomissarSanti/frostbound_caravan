. "$PSScriptRoot\dev-env.ps1"

$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$Godot = Join-Path (Resolve-Path (Join-Path $PSScriptRoot '..\..\work\tools\godot')) 'Godot_v4.6.3-stable_win64.exe'

Start-Process -FilePath $Godot -ArgumentList '--path', $ProjectRoot
