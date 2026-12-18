# Shared GMTool3 client. Dot-source it. The token is read from ~\.claude.json at run time and never stored.
$enc = New-Object System.Text.UTF8Encoding($false)
$script:rpcId = 1; $script:hdr = $null; $script:url = $null
$LM = '/GP_Manager/GameInitializer/LevelManager:LevelManager._worldSystemConfigAsset.items'

function Send-Rpc($method, $params) {
  $script:rpcId++
  $body = @{ jsonrpc = '2.0'; id = $script:rpcId; method = $method; params = $params } | ConvertTo-Json -Depth 12 -Compress
  $r = Invoke-WebRequest $script:url -Method Post -Body $enc.GetBytes($body) -ContentType 'application/json' -Headers $script:hdr -UseBasicParsing -TimeoutSec 20
  if ($r.Headers['Mcp-Session-Id']) { $script:hdr['Mcp-Session-Id'] = $r.Headers['Mcp-Session-Id'] }
  $t = $enc.GetString($r.RawContentStream.ToArray())
  if ($t -match '(?m)^data:\s*(\{.*)$') { $t = $Matches[1] }
  return $t | ConvertFrom-Json
}
function Connect-Gm {
  $cfg = [IO.File]::ReadAllText("$env:USERPROFILE\.claude.json")
  $m = [regex]::Match($cfg, '"gmtool3":\s*\{[^}]*?"url":\s*"([^"]+)"[^}]*?"Authorization":\s*"([^"]+)"')
  if (-not $m.Success) { throw 'Khong tim thay gmtool3 (url + Authorization) trong ~\.claude.json' }
  $script:url = $m.Groups[1].Value
  $script:hdr = @{ Authorization = $m.Groups[2].Value; Accept = 'application/json, text/event-stream' }
  $null = Send-Rpc 'initialize' @{ protocolVersion = '2025-03-26'; capabilities = @{}; clientInfo = @{ name = 'mcp-check'; version = '1.0' } }
}
function Invoke-Top($name, $toolArgs = @{}) {
  return ((Send-Rpc 'tools/call' @{ name = $name; arguments = $toolArgs }).result.content | Where-Object type -eq 'text' | Select-Object -First 1).text
}
function Get-Tool($name, $toolArgs = @{}) { return (Send-Rpc 'tools/call' @{ name = 'gm_call'; arguments = @{ tool = $name; args = $toolArgs } }).result.content }
function Get-Text($name, $toolArgs = @{}) { return (Get-Tool $name $toolArgs | Where-Object type -eq 'text' | Select-Object -First 1).text }
function Invoke-Gm($cmd) { return Invoke-Top 'gm_execute' @{ command = $cmd } }
function Get-Values([string[]]$paths) { return Get-Text 'gm_inspect' @{ paths = $paths } | ConvertFrom-Json }
function Test-Running { return [bool](Get-Values @('AutoPlayBatchRunner.IsRunning', 'AutoPlayBatch._phase')).'AutoPlayBatchRunner.IsRunning' }
function Get-Form { return [regex]::Match((Get-Text 'game_invisible_support_state'), 'form=(\S+)').Groups[1].Value }
function Save-Shot($file) {
  $img = Get-Tool 'gm_screenshot' | Where-Object type -eq 'image' | Select-Object -First 1
  if ($img) { [IO.File]::WriteAllBytes($file, [Convert]::FromBase64String($img.data)); return $true }
  return $false
}
function Add-Line($file, $text) { [IO.File]::AppendAllText($file, $text + "`n", $enc) }
function Close-Popup {
  # A Home popup stays on top of the level the batch opens and hides it in every screenshot.
  foreach ($try in 1..4) {
    $j = Invoke-Top 'gm_ui_tree' @{ actionable_only = $true } | ConvertFrom-Json
    $b = $j.controls | Where-Object { $_.path -match 'Popup' -and $_.path -match '/(ButtonClose|BtnClose)$' } | Select-Object -First 1
    if (-not $b) { return }
    "Dong popup: $($b.path)"; $null = Invoke-Top 'gm_tap_element' @{ query = $b.id; wait_gone = $true }
    Start-Sleep -Milliseconds 800
  }
}
function Start-Batch([int]$index, [int]$total) {
  # Plan must be on and Predict off before every start, otherwise the cat dies early and the run proves nothing.
  Close-Popup | Write-Host
  $null = Invoke-Gm 'set IsAutoPlayByPredict false'
  $null = Invoke-Gm 'set IsAutoPlayByPlan true'
  if ((Invoke-Gm 'get IsAutoPlayByPlan') -notmatch 'True') { throw 'Khong bat duoc IsAutoPlayByPlan' }
  $null = Get-Text 'gm_invoke' @{ path = 'AutoPlayBatch'; method = 'SaveCheckpoint'; args = @($index, $total) }
  $null = Invoke-Gm 'autoplay-batch/Run'
}
function Read-Slots($dir) { return @(Import-Csv "$dir\raw\worlds.csv" -Encoding UTF8) }
