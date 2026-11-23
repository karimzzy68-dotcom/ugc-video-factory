# Usage: .\stitch.ps1 -Out final\ad.mp4 -Clips clips\01.mp4,clips\02.mp4,clips\03.mp4,clips\04.mp4
# Re-encodes every clip to the same format (1080x1920, 24 fps, H.264, AAC) and joins them in order.
# Add captions, music and the end card in a separate pass after this.
param(
  [Parameter(Mandatory=$true)][string]$Out,
  [Parameter(Mandatory=$true)][string[]]$Clips
)
$ErrorActionPreference = "Stop"
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw "ffmpeg not found on PATH" }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("stitch_" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp | Out-Null
$list = @()
$i = 0
foreach ($c in $Clips) {
  $i++
  $norm = Join-Path $tmp ("{0:D2}.mp4" -f $i)
  ffmpeg -y -loglevel error -i $c -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,setsar=1" -r 24 -c:v libx264 -crf 17 -pix_fmt yuv420p -c:a aac -ar 44100 -ac 2 $norm
  $list += "file '" + ($norm -replace '\\','/') + "'"
}
$listFile = Join-Path $tmp "list.txt"
$list | Set-Content -Encoding ascii $listFile
New-Item -ItemType Directory -Force -Path (Split-Path $Out -Parent) | Out-Null
ffmpeg -y -loglevel error -f concat -safe 0 -i $listFile -c copy $Out
Remove-Item -Recurse -Force $tmp
Write-Output "Wrote $Out"
ffprobe -v error -show_entries format=duration -of csv=p=0 $Out | ForEach-Object { Write-Output "Duration: $_ s (keep under your length limit)" }
