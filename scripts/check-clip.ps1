# Usage: .\check-clip.ps1 -Clip clips\01.mp4 [-Line "the intended spoken line"]
# Free checks: frame sheet, audio extract, speech-end detection, optional Whisper transcript.
# Needs ffmpeg on PATH. Whisper is optional (pip install openai-whisper).
param(
  [Parameter(Mandatory=$true)][string]$Clip,
  [string]$Line = ""
)
$ErrorActionPreference = "Stop"
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw "ffmpeg not found on PATH" }
$base = [IO.Path]::Combine((Split-Path $Clip -Parent), [IO.Path]::GetFileNameWithoutExtension($Clip))

# 1. Frame sheet: 2 frames per second, 6 per row, up to 24 frames (12 s). Look for face-size drift, glances, product blur or warping.
ffmpeg -y -loglevel error -i $Clip -vf "fps=2,scale=240:-1,tile=6x4" -frames:v 1 -update 1 "$base`_sheet.jpg"
Write-Output "Frame sheet: $base`_sheet.jpg"

# 2. Audio for Whisper.
ffmpeg -y -loglevel error -i $Clip -vn -ar 16000 -ac 1 "$base.wav"

# 3. Where does speech end? (trim about 0.5 s after the last word)
Write-Output "Silence detection (speech ends where a long silence_start appears):"
$ErrorActionPreference = "Continue"   # ffmpeg writes its log to stderr
ffmpeg -hide_banner -i "$base.wav" -af "silencedetect=n=-35dB:d=0.25" -f null - 2>&1 | ForEach-Object { "$_" } | Select-String "silence_(start|end)"

# 4. Whisper transcript, if installed. Use the 'small' model; 'medium' can crash on some machines.
if (Get-Command whisper -ErrorAction SilentlyContinue) {
  whisper "$base.wav" --model small --language en --output_format txt --output_dir (Split-Path $base -Parent) | Out-Null
  $txt = Get-Content "$base.txt" -Raw
  Write-Output "Transcript: $txt"
  if ($Line) { Write-Output "Intended:   $Line"; Write-Output "Compare by eye: extra, missing or garbled words mean re-render." }
} else {
  Write-Output "Whisper not installed: listen to the clip yourself."
}
Write-Output "Reminder: Whisper cannot judge accent or delivery. Listen before approving."
