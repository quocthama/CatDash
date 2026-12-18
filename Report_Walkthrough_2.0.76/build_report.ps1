$root = $PSScriptRoot; $r = "$root\raw"; $enc = New-Object System.Text.UTF8Encoding($true)
function Esc($s) { return [Net.WebUtility]::HtmlEncode([string]$s) }
function Img($f) { return 'data:image/jpeg;base64,' + [Convert]::ToBase64String([IO.File]::ReadAllBytes("$r\$f")) }
$rows = [IO.File]::ReadAllText("$r\batch_rows.json") | ConvertFrom-Json
$by = @{}; $i = 0; foreach ($x in $rows) { $by["$($x.levelId)"] = @{ row = $x; idx = $i }; $i++ }
$forms = @{}
foreach ($l in [IO.File]::ReadAllLines("$r\samples.csv")) { $p = $l -split ','; if ($p.Count -ge 7 -and $p[2] -eq 'playing' -and $p[6]) { $k = [int]$p[1]; if (-not $forms[$k]) { $forms[$k] = @() }; if ($forms[$k] -notcontains $p[6]) { $forms[$k] += $p[6] } } }
foreach ($l in [IO.File]::ReadAllLines("$r\retries.txt")) { if ($l -match 'idx (\d+) attempt.*forms (\S+)$') { $k = [int]$Matches[1]; foreach ($f in ($Matches[2] -split '>')) { if (-not $forms[$k]) { $forms[$k] = @() }; if ($forms[$k] -notcontains $f) { $forms[$k] += $f } } } }
$notes = @{
  '2145' = 'AutoPlay Plan fail 3/3 lần tại 9% (hangCactus). Đổi sang AutoPlay Predict: complete được 100%.'
  '2147' = 'AutoPlay Plan fail 4/4 lần tại 91% (bigCactus). Đổi sang AutoPlay Predict từ 89%: complete được 100%.'
  '2264' = 'Mảng tím trơn bên phải màn hình ở 53%, gặp 1/2 lần (D-02).'
  '2150' = 'Log error "Cannot generate 9 slice", gặp 2/2 lần; không thấy lỗi trên ảnh (D-03).'
  '2176' = 'Đặt 5 lồng mèo, config cấp 4 slot (D-01).'
  '2178' = 'Đặt 5 lồng mèo, config cấp 4 slot (D-01).'
  '2185' = 'Đặt 5 lồng mèo, config cấp 3 slot (D-01).'
}
$csv = @('World,Vị trí,Level ID,Tên bài,Start,Complete,Status,% khi fail,Vật cản,Số lần chạy,Thời gian (s),Form gặp trong level,Ghi chú')
$body = ''; $lastWorld = ''
$extra = @{ 0=1;1=1;2=1;3=1;4=1;5=1;6=1;7=1;8=1;13=1;64=1 }
foreach ($w in (Import-Csv "$r\worlds.csv")) {
  if ($w.world -ne $lastWorld) { $lastWorld = $w.world; $body += "<tr class='w'><td colspan='8'>World $($w.worldOrder): $(Esc $w.world)</td></tr>" }
  if (-not $w.levelId) {
    $n = 'levelId rỗng trong config nên không có level để chạy. Node được tắt trên map, người chơi không thấy.'
    $body += "<tr><td>$($w.pos)</td><td>-</td><td>(ô trống)</td><td><span class='s n'>Không test được</span></td><td>-</td><td>-</td><td>-</td><td>$n</td></tr>"
    $csv += "`"$($w.world)`",$($w.pos),,(ô trống),-,-,Không test được,,,0,,,`"$n`""; continue
  }
  $b = $by[$w.levelId]; $x = $b.row; $ix = $b.idx; $f = ($forms[$ix] -join ', ')
  $runs = 1; if ($extra[$ix]) { $runs = 2 }; if ($w.levelId -eq '2155') { $runs = 4 }; if ($w.levelId -eq '2145') { $runs = 4 }; if ($w.levelId -eq '2147') { $runs = 5 }
  $note = [string]$notes[$w.levelId]
  if ($x.outcome -eq 'win') { $st = 'Pass'; $c = 'p'; $pc = ''; $ob = '' } else { $st = 'Fail bằng AutoPlay, level qua được'; $c = 'f'; $pc = "$($x.deathPercent)%"; $ob = $x.deathReason }
  $body += "<tr><td>$($w.pos)</td><td>$($w.levelId)</td><td>$(Esc $x.levelName)</td><td><span class='s $c'>$st</span></td><td>$pc</td><td>$runs</td><td>$f</td><td>$(Esc $note)</td></tr>"
  $csv += "`"$($w.world)`",$($w.pos),$($w.levelId),`"$($x.levelName)`",OK,OK,`"$st`",$pc,$ob,$runs,$([math]::Round($x.realSeconds)),`"$f`",`"$($note -replace '"','""')`""
}
$names = [ordered]@{ Dash='Mèo chạy thường'; UFO='UFO'; Ball='Bóng tròn'; Flying='Chong chóng'; Spider='Spider'; Rocket='Rocket'; Jetpack='Jetpack (mình đoán là "coca", nhờ QA xác nhận)' }
$ft = ''; foreach ($k in $names.Keys) { $n = @($forms.Keys | Where-Object { $forms[$_] -contains $k }).Count; $ft += "<tr><td>$k</td><td>$($names[$k])</td><td>$n</td><td><span class='s p'>Không stuck</span></td></tr>" }
$html = @"
<!DOCTYPE html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Walkthrough World Map - Cat Dash 2.0.76</title><style>
body{font:15px/1.55 "Segoe UI",Arial,sans-serif;color:#1d2433;background:#fff;margin:0 auto;max-width:1120px;padding:32px 24px}
h1{font-size:26px;margin:0 0 4px}h2{font-size:19px;margin:36px 0 10px}h3{font-size:16px;margin:22px 0 4px}p{margin:6px 0;max-width:820px}.m{color:#5b6475}
table{border-collapse:collapse;width:100%;font-size:14px}th,td{text-align:left;padding:7px 10px;border-bottom:1px solid #e3e6ec;vertical-align:top}th{background:#f4f6f9;position:sticky;top:0}
.w td{background:#e9eef7;font-weight:600}.s{display:inline-block;padding:1px 8px;border-radius:4px;font-weight:600;font-size:13px}.p{background:#dff3e4;color:#14602b}.f{background:#fde8cf;color:#874600}.n{background:#e6e8ed;color:#434b5a}
.k{display:flex;gap:36px;flex-wrap:wrap;margin:18px 0}.k b{display:block;font-size:28px}.g{display:grid;grid-template-columns:repeat(auto-fit,minmax(320px,1fr));gap:14px;margin:10px 0}figure{margin:0}img{width:100%;border-radius:4px}figcaption{font-size:13px;color:#5b6475}li{margin:4px 0;max-width:820px}.t{overflow-x:auto}
</style></head><body>
<h1>Walkthrough World Map: Cat Dash 2.0.76</h1>
<p class="m">Build 202612161 · iPhone12,1 · 16/12/2026, 09:08–10:35 · Chạy bằng AutoPlay (GMTool3), tốc độ x1</p>
<p><b>Cả 70 level có nội dung đều start và complete được.</b> AutoPlay thắng 68 level ngay lượt đầu. Fire và The Ghost fail lặp lại với AutoPlay Plan, nhưng complete được khi đổi sang AutoPlay Predict. Không có level nào bị stuck và không ghi nhận exception trong lúc chơi.</p>
<div class="k"><div><b>72</b>ô trên World Map</div><div><b>68</b>Pass</div><div><b>2</b>Fail bằng AutoPlay, level qua được</div><div><b>2</b>Không test được (ô trống)</div></div>
<h2>Level bị fail</h2>
<h3>Fire (2145), Cat Fantasy: fail tại 9%, hangCactus</h3>
<p>AutoPlay Plan chết 3/3 lần ở cùng vị trí. Ngay trước đó tutorial booster Slowmo bật lên ở 8% và log báo mèo lệch khỏi đường đã tính (drift dy=1.693). Có thể tutorial làm lệch nhịp của AutoPlay. AutoPlay Predict complete được level.</p>
<p><b>Nên test tay:</b> lần đầu vào Fire, xem tutorial Slowmo có làm người chơi chết oan ở đoạn này không.</p>
<h3>The Ghost (2147), Cat Fantasy: fail tại 91%, bigCactus</h3>
<p>AutoPlay Plan chết 4/4 lần. Khi ra khỏi form Spider ở x=876, log báo <code>NO ROUTE FOUND, BUDGET-EXHAUSTED</code>, sau đó mèo chạy thẳng vào hố cactus mà không nhảy. Địa hình là hai hố nhảy bình thường. AutoPlay Predict qua được đoạn này.</p>
<div class="g"><figure><img alt="Fire 8%" src="$(Img 'R023_a2_2_p007.jpg')"><figcaption>Fire 8%: tutorial Slowmo bật ngay trước chỗ chết</figcaption></figure><figure><img alt="The Ghost 90%" src="$(Img 'R025_a3_3_p089.jpg')"><figcaption>The Ghost 90%: mèo tới mép hố mà không nhảy</figcaption></figure></div>
<h2>Vấn đề cần Dev/PO xem</h2>
<h3>D-01. Số lồng mèo nhiều hơn số slot trong config</h3>
<p>2 Phut Hon (2176) và Duck Face (2178) đặt 5 lồng nhưng có 4 slot. MATAFAKA (2185) đặt 5 lồng nhưng có 3 slot. Game chỉ hiện số mèo bằng số slot. Cần xác nhận map hay config mới đúng.</p>
<h3>D-02. LUNA BALA (2264): mảng tím trơn ở 53%</h3>
<p>Khoảng 1/4 màn hình bên phải không có background. Gặp 1/2 lần chạy, nên cần test tay thêm để có tần suất chính xác.</p>
<div class="g"><figure><img alt="Lần 1" src="$(Img 'L013_03_p052_Dash.jpg')"><figcaption>Lần 1: mảng tím bên phải</figcaption></figure><figure><img alt="Lần 2" src="$(Img 'V013_a1_3_p052.jpg')"><figcaption>Lần 2, gần cùng vị trí: bình thường</figcaption></figure></div>
<h3>D-03. Deck The Halls (2150): error "Cannot generate 9 slice"</h3>
<p>4 error mỗi lần chạy, lặp lại 2/2 lần. Một sprite 9-slice quá lớn (192.256 vertices). Không thấy lỗi trên ảnh đã chụp.</p>
<h3>D-04. Error và warning lặp lại ở nhiều level</h3>
<ul><li>Error <code>MapItemConfigDataSkin … DeactivateTarget</code> ở cactus, bee, coin, jump ring và nhiều vật phẩm khác.</li><li>Warning <code>Could not find skin</code>: 29 skin, nhiều nhất là Cat_Brown, game dùng Cat_Girl thay thế.</li><li>Chưa thấy ảnh hưởng rõ trên hình, nhưng làm nhiễu log.</li></ul>
<h2>Form skin</h2>
<p>Mọi level chứa các form dưới đây đều tới đích. Khi ra khỏi form, không thấy mèo bị kẹt.</p>
<table><tr><th>Form trong game</th><th>Mô tả</th><th>Số level gặp</th><th>Kết quả</th></tr>$ft</table>
<p class="m">Form được ghi khoảng 2 giây một lần, nên đoạn form rất ngắn có thể không được đếm.</p>
<h2>Kết quả từng level</h2>
<div class="t"><table><tr><th>Vị trí</th><th>ID</th><th>Bài</th><th>Status</th><th>% fail</th><th>Số lần chạy</th><th>Form</th><th>Ghi chú</th></tr>$body</table></div>
<h2>Giới hạn của lượt test</h2>
<ul>
<li><b>AutoPlay không thay được người chơi:</b> Pass nghĩa là level có đường đi tới đích, không nói lên độ khó hay cảm giác chơi.</li>
<li><b>Level được mở trực tiếp:</b> chưa test nút Play ở Level Detail, màn kết quả, nhận thưởng, và điều kiện mở khóa level.</li>
<li><b>Hiển thị kiểm tra bằng ảnh:</b> mỗi level có 1–7 ảnh ở lượt chính, nên lỗi thoáng qua có thể bị sót. Bảng debug che góc dưới trái ở lượt chạy đầu.</li>
<li><b>Chưa test:</b> chết và hồi sinh tại checkpoint, nhạc khớp nhịp, các biến thể DDA, level Tutorial 2120, Demon/Song Inventory ngoài World Map.</li>
<li><b>Các lượt không tính:</b> The Ghost fail 4%, Fire fail 21%, Northern Lights fail 13% xảy ra khi AutoPlay Plan đã bị tắt. Northern Lights chạy lại đúng cách thì win 3/3.</li>
<li><b>Batch từng bị treo khoảng 7 phút</b> do lệnh Stop gửi lúc level đang load, kèm 2 NullReferenceException. Đây là lỗi khi điều khiển tool, sau đó app được mở lại.</li>
<li><b>Dữ liệu thiết bị:</b> song_start tăng từ 2 lên 7, chưa rõ nguyên nhân. Lượt chạy có gửi event analytics.</li>
</ul></body></html>
"@
[IO.File]::WriteAllText("$root\Report_WorldMap_2.0.76.html", $html, $enc)
[IO.File]::WriteAllLines("$root\Report_WorldMap_2.0.76.csv", $csv, $enc)
"html $([math]::Round((Get-Item "$root\Report_WorldMap_2.0.76.html").Length/1KB)) KB | csv rows $($csv.Count - 1)"
"pass $(@($csv | Where-Object { $_ -match ',"Pass",' }).Count) fail $(@($csv | Where-Object { $_ -match 'Fail bằng' }).Count) na $(@($csv | Where-Object { $_ -match 'Không test được,' }).Count)"
foreach ($k in $names.Keys) { "$k $(@($forms.Keys | Where-Object { $forms[$_] -contains $k }).Count)" }
"levels without form: " + ((0..69 | Where-Object { -not $forms[$_] }) -join ',')
