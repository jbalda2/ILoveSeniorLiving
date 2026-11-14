param(
  [string]$Pptx = "C:\Users\jbalda\ILoveSeniorLiving\I Love SL Video\I_Love_Senior_Living_Board_Preview_Enhanced (first version).pptx",
  [string]$OutDir = "C:\Users\jbalda\ILoveSeniorLiving\I Love SL Video\build"
)

$ErrorActionPreference = "Stop"
$slidesDir = Join-Path $OutDir "slides"
$notesDir  = Join-Path $OutDir "notes"
New-Item -ItemType Directory -Force -Path $slidesDir | Out-Null
New-Item -ItemType Directory -Force -Path $notesDir  | Out-Null

$pp = New-Object -ComObject PowerPoint.Application
try {
  # ppShowWindowMinimized = 2; some versions of PP require visible window when exporting, but try without first.
  $pres = $pp.Presentations.Open($Pptx, $true, $false, $false)  # ReadOnly, Untitled, WithWindow
  $count = $pres.Slides.Count
  Write-Output "SlideCount=$count"

  for ($i = 1; $i -le $count; $i++) {
    $slide = $pres.Slides.Item($i)
    $num = "{0:D2}" -f $i
    $png = Join-Path $slidesDir "slide_$num.png"
    # Export at 1920x1080
    $slide.Export($png, "PNG", 1920, 1080)

    # Extract speaker notes
    $notesText = ""
    try {
      if ($slide.HasNotesPage) {
        $np = $slide.NotesPage
        foreach ($shape in $np.Shapes) {
          if ($shape.HasTextFrame -and $shape.TextFrame.HasText) {
            # Notes placeholder typically is index 2 (Type 2 = ppPlaceholderBody for notes)
            try {
              if ($shape.PlaceholderFormat.Type -eq 2) {
                $notesText = $shape.TextFrame.TextRange.Text
                break
              }
            } catch {}
          }
        }
        if (-not $notesText) {
          # Fallback: concatenate any non-empty text frames except slide number
          foreach ($shape in $np.Shapes) {
            if ($shape.HasTextFrame -and $shape.TextFrame.HasText) {
              $t = $shape.TextFrame.TextRange.Text
              if ($t -and $t.Trim().Length -gt 3) {
                $notesText += "`n" + $t
              }
            }
          }
        }
      }
    } catch {
      Write-Warning ("Notes extraction failed on slide {0}: {1}" -f $i, $_)
    }
    $notesFile = Join-Path $notesDir "slide_$num.txt"
    [System.IO.File]::WriteAllText($notesFile, $notesText, [System.Text.UTF8Encoding]::new($false))
    Write-Output ("Slide {0}: png={1} chars={2}" -f $i, (Test-Path $png), $notesText.Length)
  }
  $pres.Close()
} finally {
  $pp.Quit()
  [System.Runtime.InteropServices.Marshal]::ReleaseComObject($pp) | Out-Null
  [GC]::Collect(); [GC]::WaitForPendingFinalizers()
}
Write-Output "DONE"
