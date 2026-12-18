# Replays single levels by index (0-based, column idx in worlds.csv). -SwitchAt pct hands over from Plan to Predict at that percent.
param([Parameter(Mandatory)][string]$Dir, [Parameter(Mandatory)][int[]]$Index, [int]$Times = 2, [double[]]$ShotFrom = @(0), [double]$SwitchAt = -1, [string]$Tag = 'R')
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\gm.ps1"
$raw = "$Dir\raw"
if (-not (Test-Path "$raw\state.json")) { throw 'Chay preflight.ps1 truoc' }
$slots = Read-Slots $Dir; $total = @($slots | Where-Object levelId).Count
Connect-Gm
$null = Get-Text 'gm_unity_log' @{ enabled = $true }
$pos = 0
foreach ($i in $Index) {
  $from = $ShotFrom[[math]::Min($pos, $ShotFrom.Count - 1)]; $pos++
  $id = ($slots | Where-Object { $_.idx -eq "$i" } | Select-Object -First 1).levelId
  foreach ($a in 1..$Times) {
    if (Test-Running) { throw 'Batch dang chay; khong chay lai chong len' }
    Start-Batch $i $total
    $t0 = Get-Date; $shot = 0; $max = 0; $sw = $false; $forms = @(); $next = $i; $shotAt = Get-Date
    while (((Get-Date) - $t0).TotalSeconds -lt 240) {
      $next = [int](Get-Values @('AutoPlayBatch._report.nextIndex', 'AutoPlayBatch._phase')).'AutoPlayBatch._report.nextIndex'
      if ($next -gt $i) { break }
      $run = Get-Text 'game_mini_revive_run' | ConvertFrom-Json
      if ($run.state -eq 'playing') {
        $p = [double]$run.pct; if ($p -gt $max) { $max = $p }
        if ($SwitchAt -ge 0 -and -not $sw -and $p -ge $SwitchAt) { $sw = $true; $null = Invoke-Gm 'set IsAutoPlayByPredict true'; $null = Invoke-Gm 'set IsAutoPlayByPlan false' }
        $f = Get-Form; if ($f -and ($forms.Count -eq 0 -or $forms[-1] -ne $f)) { $forms += $f }
        if ($p -ge $from -and $shot -lt 16 -and (Get-Date) -ge $shotAt) {
          $shot++; $null = Save-Shot ("$raw\{0}{1:000}_a{2}_{3:00}_p{4:000}.jpg" -f $Tag, $i, "$a$(if ($SwitchAt -ge 0) { 's' })", $shot, [int]$p)
          $gap = if ($from -le 10) { 4 } else { 0 }; $shotAt = (Get-Date).AddSeconds($gap)
        }
      }
      Start-Sleep -Milliseconds 250
    }
    # The result line is read before Stop, while it is still among the latest lines.
    $j = Invoke-Top 'gm_logs' @{ tail = $true; limit = 5; tag = 'AutoPlayBatch' } | ConvertFrom-Json
    $msg = [string]($j.lines | Where-Object { $_.message -match ('^\[AutoPlayBatch\] ' + ($i + 1) + '/\d+ .* x\d') } | Select-Object -Last 1).message
    # Stop only once the next level is really playing: a Stop during loading hangs the batch.
    $w = 0; while ((Test-Running) -and $w -lt 60) { $s = Get-Text 'game_mini_revive_run'; if ($s -match '"state":"playing"' -and $s -match '"pct":([\d.]+)' -and [double]$Matches[1] -gt 1) { break }; Start-Sleep -Milliseconds 500; $w++ }
    if (Test-Running) { $null = Invoke-Gm 'autoplay-batch/Stop' }
    $w = 0; while ((Test-Running) -and $w -lt 130) { Start-Sleep -Milliseconds 900; $w++ }
    $m = [regex]::Match($msg, ' x\d+ (\w+)(?: ([\d.]+)%)?(?: (.*))?$')
    $o = [pscustomobject]@{ idx = $i; levelId = $id; attempt = $a; controller = $(if ($sw) { "Predict tu $SwitchAt%" } else { 'Plan' }); valid = [bool]($m.Success -and $next -gt $i); outcome = $m.Groups[1].Value; deathPercent = $m.Groups[2].Value; deathReason = $m.Groups[3].Value.Trim(); maxPct = [math]::Round($max, 1); forms = ($forms -join '>'); at = (Get-Date -Format s) }
    $line = $o | ConvertTo-Json -Compress; $line; Add-Line "$raw\retries.jsonl" $line
    if (Test-Running) { throw 'Batch khong dung lai duoc; can kiem tra thiet bi' }
    Start-Sleep -Seconds 2
  }
}
