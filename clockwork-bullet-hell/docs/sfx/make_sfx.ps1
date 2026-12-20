# Mixes the sound effects listed in sfx.txt into assets/audio/sfx/ (all of them, about 5 s).
# Needs FluidSynth and MuseScore_General.sf2 (see docs/music/make_music.ps1) and a folder with the
# five CC0 packs from opengameart.org, the audio files of each unpacked flat into <packs>\dl_<name>\files:
#   wood = 100-CC0-wood-metal-SFX.zip, sfx = 100-CC0-SFX_0.zip, weap = weapons-apparel.zip,
#   rpg = RPGsounds_Kenney.zip, ui = kenney_interfaceSounds.zip
param([Parameter(Mandatory)][string]$exe, [Parameter(Mandatory)][string]$font, [Parameter(Mandatory)][string]$packs, [string]$out)
$docs = Split-Path $PSScriptRoot
if (-not $out) { $out = Join-Path (Split-Path $docs) 'assets\audio\sfx' }
$tmp = Join-Path $env:TEMP 'clockwork_sfx'
New-Item -ItemType Directory -Force $tmp, $out | Out-Null
$code = ('Snd.cs', 'Sfx.cs' | ForEach-Object { [IO.File]::ReadAllText("$PSScriptRoot\$_") -replace '(?m)^using .*$', '' }) -join "`n"
Add-Type -TypeDefinition ([IO.File]::ReadAllText("$docs\music\Score.cs") + "`n" + $code) -ReferencedAssemblies System.Core
[Sfx]::Make([IO.File]::ReadAllText("$PSScriptRoot\sfx.txt"), $packs, $exe, $font, $tmp, $out)
