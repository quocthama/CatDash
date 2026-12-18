# Read-only: saves the game's log lines to raw\log.jsonl until the sampler writes BATCH_END.
$src = [IO.File]::ReadAllText("$PSScriptRoot\poller.ps1")
$head = $src.Substring(0, $src.IndexOf('$null = Send-Rpc')) -replace '(?s)^.*?param\([^\n]*\n', ''
$Out = "$PSScriptRoot\raw"
Invoke-Expression $head
$null = Send-Rpc 'initialize' @{ protocolVersion = '2025-03-26'; capabilities = @{}; clientInfo = @{ name = 'mcp-check'; version = '1.0' } }
$since = 0; $lim = 25; $errs = 0; $end = (Get-Date).AddMinutes(110)
while ((Get-Date) -lt $end) {
  try {
    do {
      $t = ((Send-Rpc 'tools/call' @{ name = 'gm_logs'; arguments = @{ since = $since; limit = $lim; include_stack = $false } }).result.content | Where-Object type -eq 'text' | Select-Object -First 1).text
      $j = $t | ConvertFrom-Json
      if ($j.oversized) { if ($lim -gt 3) { $lim = 3; $got = $lim; continue } else { Add-Line 'log_gaps.txt' "skipped 3 lines after $since"; $since += 3; $got = $lim; continue } }
      foreach ($l in $j.lines) { Add-Line 'log.jsonl' ($l | ConvertTo-Json -Compress) }
      $got = @($j.lines).Count
      if ($j.next -gt $since) { $since = $j.next }; if ($got -ge $lim) { $full = $true } else { $full = $false }; $lim = 25; if ($full) { $got = $lim }
    } while ($got -ge $lim)
    $errs = 0
  } catch {
    $errs++; Add-Line 'errors.txt' ("{0:HH:mm:ss} log {1}" -f (Get-Date), $_.Exception.Message)
    if ($errs -ge 8) { 'Logger stopped: 8 errors in a row'; break }
    Start-Sleep -Seconds 35
  }
  if ((Get-Content "$Out\samples.csv" -Tail 1) -eq 'BATCH_END') { 'Logger done'; break }
  Start-Sleep -Seconds 6
}
