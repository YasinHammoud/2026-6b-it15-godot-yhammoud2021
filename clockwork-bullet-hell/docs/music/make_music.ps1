# Renders the scores in Songs.cs to loopable OGG files in assets/audio/music/.
# Needs FluidSynth (github.com/FluidSynth/fluidsynth, Windows x64 zip) and MuseScore_General.sf2
# (ftp.osuosl.org/pub/musescore/soundfont/MuseScore_General, MIT). Example:
#   powershell -File docs/music/make_music.ps1 -exe C:\tools\fluidsynth\bin\fluidsynth.exe -font C:\tools\MuseScore_General.sf2 -only floor_1
param([Parameter(Mandatory)][string]$exe, [Parameter(Mandatory)][string]$font, [string[]]$only, [string]$out)
if (-not $out) { $out = Join-Path (Split-Path (Split-Path $PSScriptRoot)) 'assets\audio\music' }
$tmp = Join-Path $env:TEMP 'clockwork_music'
New-Item -ItemType Directory -Force $tmp, $out | Out-Null
$songs = [IO.File]::ReadAllText("$PSScriptRoot\Songs.cs") -replace '(?m)^using .*$', ''
Add-Type -TypeDefinition ([IO.File]::ReadAllText("$PSScriptRoot\Score.cs") + "`n" + $songs) -ReferencedAssemblies System.Core
foreach ($song in [Songs]::All()) {
    if ($only -and $only -notcontains $song.Name) { continue }
    [Studio]::Make($song, $exe, $font, $tmp, $out)
}
