# Replays single levels of the AutoPlay batch by catalog index (0-based), one attempt at a time.
param([int[]]$Index, [int]$Times = 3, [double[]]$ShotFrom = @(), [string]$Tag = 'R', [double]$SwitchAt = -1)
$src = [IO.File]::ReadAllText("$PSScriptRoot\poller.ps1")
$head = $src.Substring(0, $src.IndexOf('$null = Send-Rpc')) -replace '(?s)^.*?param\([^\n]*\n', ''
$Out = "$PSScriptRoot\raw"
Invoke-Expression $head
$null = Send-Rpc 'initialize' @{ protocolVersion = '2025-03-26'; capabilities = @{}; clientInfo = @{ name = 'mcp-check'; version = '1.0' } }
function Invoke-Gm($cmd) { return ((Send-Rpc 'tools/call' @{ name = 'gm_execute'; arguments = @{ command = $cmd } }).result.content | Select-Object -First 1).text }
function Get-Running { return ((Get-Text 'gm_inspect' @{ paths = @('AutoPlayBatchRunner.IsRunning') } | ConvertFrom-Json).'AutoPlayBatchRunner.IsRunning') }
$k = 0
foreach ($i in $Index) {
  $from = if ($k -lt $ShotFrom.Count) { $ShotFrom[$k] } else { 101 }; $k++
  foreach ($a in 1..$Times) {
    if (Get-Running) { 'Batch is still running; stopped.'; return }
    $null = Get-Text 'gm_invoke' @{ path = 'AutoPlayBatch'; method = 'SaveCheckpoint'; args = @($i, 70) }
    $null = Invoke-Gm 'autoplay-batch/Run'
    $t0 = Get-Date; $shot = 0; $maxPct = 0; $sw = $false; $forms = @()
    while (([int](Get-Text 'gm_inspect' @{ paths = @('AutoPlayBatch._report.nextIndex') } | ConvertFrom-Json).'AutoPlayBatch._report.nextIndex' -le $i) -and ((Get-Date) - $t0).TotalSeconds -lt 180) {
      $run = Get-Text 'game_mini_revive_run' | ConvertFrom-Json
      if ($run.state -eq 'playing') {
        $p = [double]$run.pct; if ($p -gt $maxPct) { $maxPct = $p }; if ($SwitchAt -ge 0 -and -not $sw -and $p -ge $SwitchAt) { $sw = $true; $null = Invoke-Gm 'set IsAutoPlayByPredict true'; $null = Invoke-Gm 'set IsAutoPlayByPlan false'; "switched at $p" }
        $f = [regex]::Match((Get-Text 'game_invisible_support_state'), 'form=(\S+)').Groups[1].Value
        if ($forms.Count -eq 0 -or $forms[-1] -ne $f) { $forms += $f }
        if ($p -ge $from -and $shot -lt 14) {
          $img = Get-Tool 'gm_screenshot' | Where-Object type -eq 'image' | Select-Object -First 1
          if ($img) { $shot++; [IO.File]::WriteAllBytes(("$Out\{0}{1:000}_a{2}_{3}_p{4:000}.jpg" -f $Tag, $i, $a, $shot, [int]$p), [Convert]::FromBase64String($img.data)) }
        }
      }
      Start-Sleep -Milliseconds 250
    }
    # Stop only once the next level is really playing: a Stop during loading hangs the batch.
    $w = 0; while ((Get-Running) -and $w -lt 60) { $s = Get-Text 'game_mini_revive_run'; if ($s -match '"state":"playing"' -and $s -match '"pct":([\d.]+)' -and [double]$Matches[1] -gt 1) { break }; Start-Sleep -Milliseconds 500; $w++ }
    if (Get-Running) { $null = Invoke-Gm 'autoplay-batch/Stop' }
    $w = 0; while ((Get-Running) -and $w -lt 100) { Start-Sleep -Milliseconds 900; $w++ }
    $log = ((Send-Rpc 'tools/call' @{ name = 'gm_logs'; arguments = @{ tail = $true; limit = 5; tag = 'AutoPlayBatch' } }).result.content | Select-Object -First 1).text | ConvertFrom-Json
    $res = ($log.lines | Where-Object { $_.message -match ('^\[AutoPlayBatch\] ' + ($i + 1) + '/\d+ .* x\d') } | Select-Object -Last 1)
    if ($SwitchAt -ge 0) { $null = Invoke-Gm 'set IsAutoPlayByPredict false' }
    $line = "switch $SwitchAt idx $i attempt $a | $($res.time) $($res.message) | maxPct $maxPct | forms $($forms -join '>')"
    $line; Add-Line 'retries.txt' $line
    Start-Sleep -Seconds 2
  }
}
