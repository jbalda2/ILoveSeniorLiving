param(
  [string]$NotesDir = "C:\Users\jbalda\ILoveSeniorLiving\I Love SL Video\build\notes",
  [string]$AudioDir = "C:\Users\jbalda\ILoveSeniorLiving\I Love SL Video\build\audio",
  [string]$VoiceMatch = "Zira",
  [int]$Rate = -1   # -10 (slow) .. 10 (fast); -1 is slightly slower than default for clarity
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Speech
New-Item -ItemType Directory -Force -Path $AudioDir | Out-Null

$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$voices = $synth.GetInstalledVoices() | ForEach-Object { $_.VoiceInfo.Name }
Write-Output ("Installed voices: " + ($voices -join ", "))

$selected = $voices | Where-Object { $_ -match $VoiceMatch } | Select-Object -First 1
if (-not $selected) {
  $selected = $voices | Where-Object { $_ -match "Female|Zira|Aria|Hazel" } | Select-Object -First 1
}
if (-not $selected) {
  $selected = $voices[0]
}
Write-Output "Using voice: $selected"
$synth.SelectVoice($selected)
$synth.Rate = $Rate

$notesFiles = Get-ChildItem $NotesDir -Filter "slide_*.txt" | Sort-Object Name
foreach ($nf in $notesFiles) {
  $base = [System.IO.Path]::GetFileNameWithoutExtension($nf.Name)
  $wav = Join-Path $AudioDir "$base.wav"
  $text = [System.IO.File]::ReadAllText($nf.FullName)
  $text = $text.Trim()
  if (-not $text) {
    # produce 1 second of silence as a placeholder
    $text = " "
  }
  $synth.SetOutputToWaveFile($wav)
  $synth.Speak($text)
  $synth.SetOutputToNull()
  Write-Output ("Wrote {0} ({1} chars)" -f $wav, $text.Length)
}
$synth.Dispose()
Write-Output "DONE"
