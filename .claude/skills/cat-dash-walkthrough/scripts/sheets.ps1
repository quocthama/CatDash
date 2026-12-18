# Contact sheets of the gameplay screenshots, plus a summary of the warnings and errors per message.
param([Parameter(Mandatory)][string]$Dir, [string]$Filter = 'L*.jpg', [string]$Name = 'sheet')
Add-Type -AssemblyName System.Drawing
$r = (Resolve-Path "$Dir\raw").Path
$all = @(Get-ChildItem "$r\$Filter" | Sort-Object Name); $per = 24; $s = 0
$font = New-Object Drawing.Font 'Arial', 11, ([Drawing.FontStyle]::Bold)
for ($o = 0; $o -lt $all.Count; $o += $per) {
  $set = @($all[$o..([math]::Min($o + $per, $all.Count) - 1)])
  $bmp = New-Object Drawing.Bitmap 1920, ([int](222 * [math]::Ceiling($set.Count / 4))); $g = [Drawing.Graphics]::FromImage($bmp); $i = 0
  foreach ($f in $set) {
    $im = [Drawing.Image]::FromFile($f.FullName); $x = ($i % 4) * 480; $y = [math]::Floor($i / 4) * 222
    $g.DrawImage($im, $x, $y, 480, 222); $g.FillRectangle([Drawing.Brushes]::Black, $x, $y, 190, 18); $g.DrawString($f.BaseName, $font, [Drawing.Brushes]::Yellow, $x, $y); $im.Dispose(); $i++
  }
  $s++; $bmp.Save(("$r\{0}_{1:00}.jpg" -f $Name, $s), [Drawing.Imaging.ImageFormat]::Jpeg); $g.Dispose(); $bmp.Dispose()
}
"images: $($all.Count) | sheets: $s"
if ($Filter -eq 'L*.jpg' -and (Test-Path "$r\worlds.csv")) {
  $none = @(Import-Csv "$r\worlds.csv" | Where-Object { $_.idx -ne '' -and -not (Test-Path ("$r\L{0:000}_*.jpg" -f [int]$_.idx)) } | ForEach-Object idx)
  if ($none.Count) { "levels without screenshots (index): $($none -join ',')" }
}
if (Test-Path "$r\log.jsonl") {
  $log = [IO.File]::ReadAllLines("$r\log.jsonl") | Where-Object { $_ } | ForEach-Object { $_ | ConvertFrom-Json }
  "log lines: $(@($log).Count). Count | levels | message (digits replaced by #)"
  $log | ForEach-Object { $k = (([string]$_.message -split "`n")[0] -replace '\d+', '#'); [pscustomobject]@{ k = "[$($_.level)] " + $k.Substring(0, [math]::Min(150, $k.Length)); idx = $_.idx } } |
    Group-Object k | Sort-Object { $_.Name -match 'xception' }, Count -Descending | Select-Object -First 40 |
    ForEach-Object { $l = @($_.Group.idx | Select-Object -Unique); "$($_.Count) | $(if ($l.Count -gt 8) { "$($l.Count) levels" } else { 'index ' + ($l -join ',') }) | $($_.Name)" }
}
if (Test-Path "$r\stuck.txt") { 'STUCK:'; [IO.File]::ReadAllLines("$r\stuck.txt") }
