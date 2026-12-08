# The Xanadu look pass's shot batch on the RTX lane (godot/xanadu/look/HANDOFF-GEMINI.md).
#   powershell -File godot/xanadu/look/shoot.ps1 -tag after1                    # the six standard views (views.json)
#   powershell -File godot/xanadu/look/shoot.ps1 -tag close1 -views views-close.json
#   a tag starting "base" draws the library as it came (KRATOR_XA_PASS=0); set KRATOR_XA_SKIP=crown,petal,... for an A/B
param([string]$tag, [string]$views = 'views.json', [string]$out = '')
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/../../..").Path
Set-Location $root
$env:PYTHONIOENCODING = 'utf-8'; $env:KRATOR_GL = 'gpu'
if ($tag -like 'base*') { $env:KRATOR_XA_PASS = '0' } else { $env:KRATOR_XA_PASS = '' }
if ($out -eq '') { $out = "$env:TEMP/xa-look/$tag" }
$out = $out.Replace('\', '/')
New-Item -ItemType Directory -Force $out | Out-Null
$batch = "$out/batch.json"
(Get-Content "$PSScriptRoot/$views" -Raw).Replace('@OUT@', $out) | Out-File $batch -Encoding ascii
$godot = 'C:/Users/travi/Downloads/Godot_v4.7.2-stable_win64_console.exe'
python tools/harness.py lock --lane rtx '--' $godot --path godot res://xanadu_open.tscn '--' --drawn "--shot-batch=$batch" *> "$out/shots.log"
"shots exit $LASTEXITCODE -> $out"
Select-String -Path "$out/shots.log" -Pattern 'look pass|softened|SHADER ERROR|SCRIPT ERROR|Parse Error' | ForEach-Object { $_.Line }
