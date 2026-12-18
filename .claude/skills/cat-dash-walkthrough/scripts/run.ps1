# Runs the AutoPlay batch over the World Map and records results, samples, warnings and screenshots. Never sends Stop.
param([Parameter(Mandatory)][string]$Dir, [int]$FromIndex = 0, [int]$MaxMinutes = 150, [int]$ShotEvery = 8)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\gm.ps1"
$raw = "$Dir\raw"
if (-not (Test-Path "$raw\state.json")) { throw 'Chay preflight.ps1 truoc' }
$total = @(Read-Slots $Dir | Where-Object levelId).Count
Connect-Gm
if (Test-Running) { throw 'Batch dang chay san; khong khoi dong chong len' }
$null = Get-Text 'gm_unity_log' @{ enabled = $true }
$since = 0; $tail = Invoke-Top 'gm_logs' @{ tail = $true; limit = 1 } | ConvertFrom-Json; if ($tail.next) { $since = $tail.next }
Start-Batch $FromIndex $total
Start-Sleep -Seconds 3

$end = (Get-Date).AddMinutes($MaxMinutes); $last = ''; $n = 0; $errs = 0; $k = 0; $lim = 20
$shotAt = Get-Date; $logAt = Get-Date; $lastMove = Get-Date; $lastPos = ''
function Save-Rows {
  while ($true) {
    $t = Get-Text 'gm_inspect' @{ path = "AutoPlayBatch._report.rows[$script:k]"; depth = 1 }
    if ($t -notmatch '"levelId"') { break }
    Add-Line "$raw\rows.jsonl" $t; $script:k++
  }
}
function Save-Logs($idx) {
  while ($true) {
    $j = Invoke-Top 'gm_logs' @{ since = $script:since; limit = $script:lim; level = 'warning'; include_stack = $false } | ConvertFrom-Json
    if ($j.oversized) { if ($script:lim -le 1) { $script:since++; $script:lim = 20 } else { $script:lim = [math]::Max(1, [int]($script:lim / 2)) }; continue }
    $c = @($j.lines).Count
    foreach ($l in $j.lines) { Add-Line "$raw\log.jsonl" ([pscustomobject]@{ idx = $idx; time = $l.time; level = $l.level; message = $l.message } | ConvertTo-Json -Compress) }
    $full = $c -ge $script:lim
    if ($j.next -gt $script:since) { $script:since = $j.next } else { break }
    $script:lim = 20
    if (-not $full) { break }
  }
}
while ((Get-Date) -lt $end) {
  try {
    $v = Get-Values @('AutoPlayBatch._report.nextIndex', 'AutoPlayBatchRunner.IsRunning')
    $idx = $v.'AutoPlayBatch._report.nextIndex'
    $run = Get-Text 'game_mini_revive_run' | ConvertFrom-Json
    $form = Get-Form
    Add-Line "$raw\samples.csv" ("{0:HH:mm:ss},{1},{2},{3},{4},{5},{6}" -f (Get-Date), $idx, $run.state, $run.lives, [math]::Round([double]$run.pct, 1), [math]::Round([double]$run.x, 1), $form)
    $here = "$idx|$([math]::Round([double]$run.x, 1))"
    if ($here -ne $lastPos) { $lastPos = $here; $lastMove = Get-Date }
    elseif (((Get-Date) - $lastMove).TotalSeconds -gt 60) { "STUCK? index $idx dung yen hon 60 giay tai $([math]::Round([double]$run.pct,1))%"; Add-Line "$raw\stuck.txt" "$(Get-Date -Format s) idx $idx pct $($run.pct) form $form"; $null = Save-Shot "$raw\STUCK_$($idx)_$(Get-Date -Format HHmmss).jpg"; $lastMove = Get-Date }
    if ("$idx" -ne $last) { $last = "$idx"; $n = 0; Save-Rows }
    if ($run.state -eq 'playing' -and (Get-Date) -ge $shotAt) {
      $n++; $null = Save-Shot ("$raw\L{0:000}_{1:00}_p{2:000}_{3}.jpg" -f [int]$idx, $n, [int]$run.pct, $form)
      $shotAt = (Get-Date).AddSeconds($ShotEvery)
    }
    if ((Get-Date) -ge $logAt) { Save-Logs $idx; $logAt = (Get-Date).AddSeconds(10) }
    $errs = 0
    if ($v.'AutoPlayBatchRunner.IsRunning' -eq $false) { Save-Rows; Save-Logs $idx; 'Batch ended'; break }
  } catch {
    $errs++; Add-Line "$raw\errors.txt" ("{0:HH:mm:ss} {1}" -f (Get-Date), $_.Exception.Message)
    if ($errs -ge 8) { 'Dung: 8 loi ket noi lien tiep. App co the da thoat.'; break }
    Start-Sleep -Seconds 35
    try { Connect-Gm } catch { }
  }
  Start-Sleep -Milliseconds 2000
}
$done = @(); if (Test-Path "$raw\rows.jsonl") { $done = @([IO.File]::ReadAllLines("$raw\rows.jsonl") | Where-Object { $_ } | ForEach-Object { $_ | ConvertFrom-Json }) }
$ids = @($done | ForEach-Object levelId | Select-Object -Unique)
"levels recorded: $($ids.Count)/$total"
$done | Group-Object outcome | ForEach-Object { "  $($_.Name): $($_.Count)" }
$slots = Read-Slots $Dir
$done | Where-Object { $_.outcome -ne 'win' } | ForEach-Object { $r = $_; $i = ($slots | Where-Object levelId -eq $r.levelId | Select-Object -First 1).idx; "  index $i | $($r.levelName) ($($r.levelId)) | $($r.outcome) | $($r.deathPercent)% | $($r.deathReason)" }
$miss = @($slots | Where-Object { $_.levelId -and $ids -notcontains $_.levelId }); if ($miss.Count) { "missing index: " + (($miss | ForEach-Object idx) -join ',') }
