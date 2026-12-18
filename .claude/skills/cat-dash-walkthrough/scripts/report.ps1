# Builds artifact\index.html and Report_WorldMap.csv from raw\ and findings.json.
param([Parameter(Mandatory)][string]$Dir)
$ErrorActionPreference = 'Stop'
$Dir = (Resolve-Path $Dir).Path; $r = "$Dir\raw"; $utf = New-Object System.Text.UTF8Encoding($false)
function Esc($s) { return [Net.WebUtility]::HtmlEncode([string]$s) }
function Read-Jsonl($f) { if (Test-Path $f) { return @([IO.File]::ReadAllLines($f) | Where-Object { $_ } | ForEach-Object { $_ | ConvertFrom-Json }) }; return @() }
function Figures($list) {
  $h = ''; foreach ($im in @($list | Where-Object { $_ })) {
    $f = "$r\$($im.file)"; if (-not (Test-Path $f)) { Write-Warning "Thieu anh $($im.file)"; continue }
    $h += "<figure><img alt=`"$(Esc $im.caption)`" src=`"data:image/jpeg;base64,$([Convert]::ToBase64String([IO.File]::ReadAllBytes($f)))`"><figcaption>$(Esc $im.caption)</figcaption></figure>"
  }
  if ($h) { return "<div class='g'>$h</div>" }; return ''
}
function Blocks($list) { $h = ''; foreach ($b in @($list | Where-Object { $_ })) { $h += "<h3>$(Esc $b.title)</h3><p>$(Esc $b.text)</p>$(Figures $b.images)" }; return $h }

$info = [IO.File]::ReadAllText("$Dir\findings.json", [Text.Encoding]::UTF8) | ConvertFrom-Json
$slots = @(Import-Csv "$r\worlds.csv" -Encoding UTF8)
$main = @{}; foreach ($x in (Read-Jsonl "$r\rows.jsonl")) { $q = "$($x.levelId)"; if (-not $main[$q]) { $main[$q] = @() }; $main[$q] += $x }
$re = @{}; foreach ($x in (Read-Jsonl "$r\retries.jsonl")) { if ($x.valid) { $k = "$($x.levelId)"; if (-not $re[$k]) { $re[$k] = @() }; $re[$k] += $x } }
$forms = @{}
function Add-Form($i, $f) { if ($f) { if (-not $forms["$i"]) { $forms["$i"] = @() }; if ($forms["$i"] -notcontains $f) { $forms["$i"] += $f } } }
if (Test-Path "$r\samples.csv") { foreach ($l in [IO.File]::ReadAllLines("$r\samples.csv")) { $p = $l -split ','; if ($p.Count -ge 7 -and $p[2] -eq 'playing') { Add-Form ([int]$p[1]) $p[6] } } }
foreach ($k in $re.Keys) { foreach ($x in $re[$k]) { foreach ($f in ("$($x.forms)" -split '>')) { Add-Form $x.idx $f } } }

$S_PASS = 'Pass'; $S_SOFT = 'Fail bằng AutoPlay, level qua được'; $S_FAIL = 'Fail'; $S_NA = 'Không test được'
$out = @()
foreach ($w in $slots) {
  $note = [string]$info.levelNotes."$($w.levelId)"
  $o = [ordered]@{ 'World' = $w.world; 'Vị trí' = $w.pos; 'Level ID' = $w.levelId; 'Tên bài' = ''; 'Start' = '-'; 'Complete' = '-'; 'Status' = $S_NA; '% khi fail' = ''; 'Vật cản' = ''; 'Số lần thắng' = ''; 'Thời gian (s)' = ''; 'Form gặp' = ''; 'Ghi chú' = $note }
  if (-not $w.levelId) { $o.'Tên bài' = '(ô trống)'; $o.'Ghi chú' = [string]$info.emptySlotNote }
  else {
    $runs = @($main[$w.levelId] | Where-Object { $_ }); $m = $runs | Select-Object -Last 1; if ($m) { $o.'Tên bài' = $m.levelName; $o.'Thời gian (s)' = [math]::Round([double]$m.realSeconds) }; if ($re[$w.levelId]) { $runs += $re[$w.levelId] }
    if ($runs.Count -eq 0) { if (-not $note) { $o.'Ghi chú' = 'Chưa chạy trong lượt này.' } }
    else {
      $win = @($runs | Where-Object { $_.outcome -eq 'win' }).Count; $bad = @($runs | Where-Object { $_.outcome -ne 'win' })
      $o.Start = 'OK'; $o.Complete = if ($win) { 'OK' } else { 'Không' }; $o.'Số lần thắng' = "$win trên $($runs.Count)"
      $o.Status = if (-not $bad.Count) { $S_PASS } elseif ($win) { $S_SOFT } else { $S_FAIL }
      if ($bad.Count) { $o.'% khi fail' = (@($bad | ForEach-Object { if ("$($_.deathPercent)") { "$($_.deathPercent)%" } else { $_.outcome } } | Select-Object -Unique) -join ', '); $o.'Vật cản' = (@($bad | ForEach-Object deathReason | Where-Object { $_ } | Select-Object -Unique) -join ', ') }
      $o.'Form gặp' = $forms["$($w.idx)"] -join ', '
    }
  }
  $out += [pscustomobject]$o
}
$out | Export-Csv "$Dir\Report_WorldMap.csv" -NoTypeInformation -Encoding UTF8

$cls = @{ $S_PASS = 'ok'; $S_SOFT = 'bad'; $S_FAIL = 'bad'; $S_NA = 'na' }; $map = ''; $body = ''
foreach ($g in ($out | Group-Object World)) {
  $cells = ''; $body += "<tr class='w'><td colspan='8'>$(Esc $g.Name)</td></tr>"
  foreach ($c in $g.Group) {
    $k = $cls[$c.Status]; $t = if ($k -eq 'bad') { ($c.'% khi fail' -split ', ')[0] } elseif ($k -eq 'na') { if ($c.'Level ID') { 'chưa' } else { 'trống' } } else { '' }
    $cells += "<i class='$k' title='$(Esc $c.'Tên bài')'>$(Esc $t)</i>"
    $body += "<tr><td>$($c.'Vị trí')</td><td>$($c.'Level ID')</td><td>$(Esc $c.'Tên bài')</td><td><span class='s $k-t'>$($c.Status)</span></td><td>$(Esc $c.'% khi fail')</td><td>$($c.'Số lần thắng')</td><td>$($c.'Form gặp')</td><td>$(Esc $c.'Ghi chú')</td></tr>"
  }
  $map += "<div class='r'><span>$(Esc $g.Name)</span><div class='c'>$cells</div></div>"
}
$cnt = @{}; foreach ($s in $S_PASS, $S_SOFT, $S_FAIL, $S_NA) { $cnt[$s] = @($out | Where-Object Status -eq $s).Count }
$kpi = "<div><b>$($out.Count)</b>ô trên World Map</div><div><b>$($cnt[$S_PASS])</b>Pass</div>"
if ($cnt[$S_FAIL]) { $kpi += "<div><b>$($cnt[$S_FAIL])</b>Fail mọi lượt</div>" }
$kpi += "<div><b>$($cnt[$S_SOFT])</b>fail bằng AutoPlay, level vẫn qua được</div><div><b>$($cnt[$S_NA])</b>không test được</div>"
$desc = @{ Dash = 'Mèo chạy thường'; Ball = 'Bóng tròn'; Flying = 'Chong chóng' }; $ft = ''
$done = @{}; foreach ($w in $slots) { if ($w.levelId) { $x = $out | Where-Object 'Level ID' -eq $w.levelId | Select-Object -First 1; $done["$($w.idx)"] = ($x.Complete -eq 'OK') } }
foreach ($f in @($forms.Values | ForEach-Object { $_ } | Select-Object -Unique | Sort-Object)) {
  $in = @($forms.Keys | Where-Object { $forms[$_] -contains $f }); $okc = @($in | Where-Object { $done[$_] }).Count
  $ft += "<tr><td>$f</td><td>$($desc[$f])</td><td>$($in.Count)</td><td>$okc</td></tr>"
}
$limits = @(
  'AutoPlay không thay được người chơi: Pass nghĩa là level có đường đi tới đích, không nói lên độ khó hay cảm giác chơi.',
  'Level được mở trực tiếp: chưa test nút Play ở Level Detail, màn kết quả, nhận thưởng và điều kiện mở khóa.',
  'Hiển thị được kiểm tra bằng ảnh chụp cách quãng, nên lỗi thoáng qua có thể bị sót.',
  'Chưa test: hồi sinh tại checkpoint, nhạc khớp nhịp, các biến thể DDA, level Tutorial, Song Inventory.',
  'Form được ghi khoảng 2 giây một lần, nên đoạn form rất ngắn có thể không được đếm.'
) + @($info.extraLimits | Where-Object { $_ })
$fails = Blocks $info.fails; $finds = Blocks $info.findings
$v = @{
  VERSION = Esc $info.version; BUILD = Esc $info.build; DEVICE = Esc $info.device; DATE = Esc $info.date; HEADLINE = Esc $info.headline; LEAD = Esc $info.lead; SUMMARY = Esc $info.summary
  KPI = $kpi; MAP = $map; FORMS = $ft; ROWS = $body; LIMITS = (($limits | ForEach-Object { "<li>$(Esc $_)</li>" }) -join '')
  FAILS = $(if ($fails) { "<h2>Level bị fail</h2>$fails" }); FINDINGS = $(if ($finds) { "<h2>Vấn đề cần Dev/PO xem</h2>$finds" })
}
$html = [IO.File]::ReadAllText("$PSScriptRoot\..\assets\template.html", [Text.Encoding]::UTF8)
foreach ($k in $v.Keys) { $html = $html.Replace("{{$k}}", [string]$v[$k]) }
New-Item -ItemType Directory -Force "$Dir\artifact" | Out-Null
[IO.File]::WriteAllText("$Dir\artifact\index.html", $html, $utf)
"slots $($out.Count) | Pass $($cnt[$S_PASS]) | Fail bang AutoPlay $($cnt[$S_SOFT]) | Fail $($cnt[$S_FAIL]) | Khong test duoc $($cnt[$S_NA])"
$out | Where-Object { $_.'% khi fail' } | ForEach-Object { "  $($_.'Level ID') $($_.'Tên bài'): $($_.'% khi fail') | win $($_.'Số lần thắng')" }
if ($html -match 'Bearer |https?://(?:10|172|192)\.') { Write-Warning 'Trang co chua token hoac IP noi bo. Khong publish.' }
