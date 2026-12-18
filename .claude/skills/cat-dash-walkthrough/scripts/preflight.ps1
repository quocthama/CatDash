# Read-only: saves the original state and the World Map level list, prints what the tester must check.
param([Parameter(Mandatory)][string]$Dir)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\gm.ps1"
Connect-Gm
New-Item -ItemType Directory -Force "$Dir\raw" | Out-Null

$ctx = Invoke-Top 'gm_context'
"context: " + $ctx.Substring(0, [math]::Min(700, $ctx.Length))
$plan = (Invoke-Gm 'get IsAutoPlayByPlan') -match 'True'
$pred = (Invoke-Gm 'get IsAutoPlayByPredict') -match 'True'
$log = -not ((Invoke-Top 'gm_logs' @{ tail = $true; limit = 1 }) -match '"unityLog"')
"mode: " + (Invoke-Gm 'get autoplay-batch/ModeLabel')
"speed: " + (Invoke-Gm 'get SpeedLabel')
"batch running: $(Test-Running) | Plan: $plan | Predict: $pred | Unity log on: $log"
if (Test-Path "$Dir\raw\state.json") { 'state.json da co, giu trang thai goc cu' }
else { [IO.File]::WriteAllText("$Dir\raw\state.json", (@{ plan = $plan; predict = $pred; unityLog = $log; at = (Get-Date -Format s) } | ConvertTo-Json), $enc) }

$rows = @(); $idx = 0
foreach ($w in 1..60) {
  $t = Get-Text 'gm_inspect' @{ path = "$LM[$w]"; depth = 1 }
  $n = [regex]::Match([string]$t, '"worldName":"([^"]*)"')
  if (-not $n.Success) { break }
  $lv = Get-Text 'gm_inspect' @{ path = "$LM[$w].levels"; depth = 2 }
  if ($lv -match '"oversized":true') {
    $lv = ''; foreach ($k in 0..60) { $one = Get-Text 'gm_inspect' @{ path = "$LM[$w].levels[$k]"; depth = 1 }; if ($one -notmatch '"levelId"') { break }; $lv += $one }
  }
  $pos = 0
  foreach ($m in [regex]::Matches($lv, '"levelId":"([^"]*)"')) {
    $pos++; $id = $m.Groups[1].Value; $i = ''
    if ($id) { $i = $idx; $idx++ }
    $rows += [pscustomobject]@{ worldOrder = $w; world = $n.Groups[1].Value; pos = $pos; levelId = $id; idx = $i }
  }
}
if ($idx -eq 0) { throw 'Khong doc duoc danh sach level. Xem references\gmtool3.md' }
$rows | Export-Csv "$Dir\raw\worlds.csv" -NoTypeInformation -Encoding UTF8
"slots: $($rows.Count) | levels: $idx | empty: $($rows.Count - $idx)"
$rows | Group-Object world | ForEach-Object { "  $($_.Name): " + (($_.Group | ForEach-Object { if ($_.levelId) { "$($_.idx)=$($_.levelId)" } else { 'EMPTY' } }) -join ' ') }
