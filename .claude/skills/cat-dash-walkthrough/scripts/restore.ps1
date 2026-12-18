# Puts Plan, Predict and the Unity log back to the state saved by preflight.ps1.
param([Parameter(Mandatory)][string]$Dir)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\gm.ps1"
$s = [IO.File]::ReadAllText("$Dir\raw\state.json") | ConvertFrom-Json
Connect-Gm
if (Test-Running) { throw 'Batch dang chay; cho xong roi moi khoi phuc' }
$null = Invoke-Gm "set IsAutoPlayByPredict $("$($s.predict)".ToLower())"
$null = Invoke-Gm "set IsAutoPlayByPlan $("$($s.plan)".ToLower())"
$null = Get-Text 'gm_unity_log' @{ enabled = [bool]$s.unityLog }
(Invoke-Gm 'get IsAutoPlayByPlan'); (Invoke-Gm 'get IsAutoPlayByPredict'); "Unity log: $($s.unityLog)"
