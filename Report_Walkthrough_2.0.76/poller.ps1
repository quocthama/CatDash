# Read-only sampler for the GMTool3 AutoPlay batch. The token is read from .claude.json, never stored here.
param([string]$Out = "$PSScriptRoot\raw", [int]$MaxMinutes = 110)
$cfg = [IO.File]::ReadAllText("$env:USERPROFILE\.claude.json")
$m = [regex]::Match($cfg, '"gmtool3":\s*\{[^}]*?"url":\s*"([^"]+)"[^}]*?"Authorization":\s*"([^"]+)"')
$url = $m.Groups[1].Value
$script:hdr = @{ Authorization = $m.Groups[2].Value; Accept = 'application/json, text/event-stream' }
$script:id = 1
$enc = New-Object System.Text.UTF8Encoding($false)

function Send-Rpc($method, $params) {
  $script:id++
  $body = @{ jsonrpc = '2.0'; id = $script:id; method = $method; params = $params } | ConvertTo-Json -Depth 12 -Compress
  $r = Invoke-WebRequest $url -Method Post -Body $enc.GetBytes($body) -ContentType 'application/json' -Headers $script:hdr -UseBasicParsing -TimeoutSec 20
  if ($r.Headers['Mcp-Session-Id']) { $script:hdr['Mcp-Session-Id'] = $r.Headers['Mcp-Session-Id'] }
  $t = $enc.GetString($r.RawContentStream.ToArray())
  if ($t -match '(?m)^data:\s*(\{.*)$') { $t = $Matches[1] }
  return $t | ConvertFrom-Json
}
function Get-Tool($name, $toolArgs = @{}) {
  return (Send-Rpc 'tools/call' @{ name = 'gm_call'; arguments = @{ tool = $name; args = $toolArgs } }).result.content
}
function Get-Text($name, $toolArgs = @{}) { return (Get-Tool $name $toolArgs | Where-Object type -eq 'text' | Select-Object -First 1).text }
function Add-Line($file, $text) { [IO.File]::AppendAllText("$Out\$file", $text + "`n", $enc) }

$null = Send-Rpc 'initialize' @{ protocolVersion = '2025-03-26'; capabilities = @{}; clientInfo = @{ name = 'mcp-check'; version = '1.0' } }
$end = (Get-Date).AddMinutes($MaxMinutes); $last = ''; $shotAt = Get-Date; $n = 0; $errs = 0
while ((Get-Date) -lt $end) {
  try {
    $rep = Get-Text 'gm_inspect' @{ paths = @('AutoPlayBatch._report.nextIndex', 'AutoPlayBatchRunner.IsRunning') }
    $j = $rep | ConvertFrom-Json
    $idx = $j.'AutoPlayBatch._report.nextIndex'
    $run = Get-Text 'game_mini_revive_run' | ConvertFrom-Json
    $sup = Get-Text 'game_invisible_support_state'
    $form = [regex]::Match($sup, 'form=(\S+)').Groups[1].Value
    Add-Line 'samples.csv' ("{0:HH:mm:ss},{1},{2},{3},{4},{5},{6}" -f (Get-Date), $idx, $run.state, $run.lives, [math]::Round([double]$run.pct, 1), [math]::Round([double]$run.x, 1), $form)
    if ($run.state -eq 'playing') {
      if ("$idx" -ne $last) {
        $last = "$idx"; $n = 0
        Add-Line 'levels.jsonl' ('{"idx":' + $idx + ',"summary":' + (Get-Text 'game_convert_level_summary') + '}')
      }
      if ((Get-Date) -ge $shotAt) {
        $img = Get-Tool 'gm_screenshot' | Where-Object type -eq 'image' | Select-Object -First 1
        if ($img) { $n++; [IO.File]::WriteAllBytes(("$Out\L{0:000}_{1:00}_p{2:000}_{3}.jpg" -f $idx, $n, [int]$run.pct, $form), [Convert]::FromBase64String($img.data)) }
        $shotAt = (Get-Date).AddSeconds(8)
      }
    }
    $errs = 0
    if ($j.'AutoPlayBatchRunner.IsRunning' -eq $false) { Add-Line 'samples.csv' 'BATCH_END'; 'Batch ended'; break }
  } catch {
    $errs++; Add-Line 'errors.txt' ("{0:HH:mm:ss} {1}" -f (Get-Date), $_.Exception.Message)
    if ($errs -ge 8) { 'Stopped: 8 errors in a row'; break }
    Start-Sleep -Seconds 35
  }
  Start-Sleep -Milliseconds 2000
}
