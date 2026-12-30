# Downloads the 604 QPC V2 page fonts and the surah-names font (run once).
$ErrorActionPreference = 'Stop'
$dir = Join-Path $PSScriptRoot '..\assets\fonts\qcf'
New-Item -ItemType Directory -Force $dir | Out-Null
$base = 'https://verses.quran.foundation/fonts/quran'
$files = @{ 'sura_names.ttf' = "$base/surah-names/v1/sura_names.ttf" }
foreach ($n in 1..604) { $files["p$n.ttf"] = "$base/hafs/v2/ttf/p$n.ttf" }
$failed = 0; $done = 0
foreach ($name in $files.Keys) {
  $done++
  $target = Join-Path $dir $name
  if (Test-Path $target) { continue }
  Write-Progress -Activity 'QCF fonts' -Status "$name ($done/605)" -PercentComplete ($done * 100 / 605)
  & curl.exe -sSfL --retry 3 -o "$target.part" $files[$name]
  if ($LASTEXITCODE -eq 0) { Move-Item -Force "$target.part" $target }
  else { $failed++; Write-Warning "Failed: $name" }
}
$all = Get-ChildItem $dir -Filter *.ttf
$mb = [math]::Round(($all | Measure-Object Length -Sum).Sum / 1MB, 1)
Write-Host "Fonts: $($all.Count)/605, $mb MB, failed: $failed"
if ($failed -gt 0) { Write-Host 'Run the script again to fetch the missing files.'; exit 1 }
