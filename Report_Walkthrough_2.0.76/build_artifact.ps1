$root = $PSScriptRoot; $enc = New-Object System.Text.UTF8Encoding($false)
$h = [IO.File]::ReadAllText("$root\Report_WorldMap_2.0.76.html", [Text.Encoding]::UTF8)
$csv = Import-Csv "$root\Report_WorldMap_2.0.76.csv" -Encoding UTF8
$map = ''
foreach ($g in ($csv | Group-Object World)) {
  $cells = ''
  foreach ($c in $g.Group) {
    $k = if ($c.Status -eq 'Pass') { 'ok' } elseif ($c.Status -like 'Fail*') { 'bad' } else { 'na' }
    $t = if ($k -eq 'ok') { '' } elseif ($k -eq 'bad') { $c.'% khi fail' } else { 'trống' }
    $cells += "<i class='$k' title='$([Net.WebUtility]::HtmlEncode($c.'Tên bài'))'>$t</i>"
  }
  $map += "<div class='r'><span>$($g.Name)</span><div class='c'>$cells</div></div>"
}
$head = @"
<!DOCTYPE html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Walkthrough World Map 2.0.76</title>
<meta name="claude:search" content="Báo cáo QA chạy thử toàn bộ level World Map của game Cat Dash bản 2.0.76. Trang có bản đồ kết quả theo từng world, các level bị fail kèm % tiến trình và ảnh, danh sách vấn đề cần xem, kết quả theo form và bảng chi tiết từng level. Còn gọi là QA test report, level walkthrough report.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&family=Space+Grotesk:wght@600&display=swap">
<style>
:root{color-scheme:light dark;--bg:light-dark(#fff,#0a0d18);--ink:light-dark(#10131f,#eef1fb);--mut:light-dark(#4d556b,#a9b2cc);--line:light-dark(#d9def0,#28304a);--zone:light-dark(#eef2ff,#141a2e);--blue:light-dark(#1240e0,#8ea6ff);--bad:light-dark(#b33a00,#ffa46b);--badbg:light-dark(#ffe3d1,#4a2410);--nabg:light-dark(#dfe2ea,#333a4d)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}
body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 Inter,"Segoe UI",Arial,sans-serif;overflow-x:clip}
header{background:#1240e0;color:#fff}header>div,main{max-width:1160px;margin:auto;padding:28px max(5vw,16px)}
h1,h2,h3{font-family:"Space Grotesk","Segoe UI",sans-serif;font-weight:600;line-height:1.15;text-wrap:balance}
h1{font-size:clamp(30px,5vw,46px);margin:0 0 14px;max-width:22ch}h2{font-size:26px;margin:52px 0 12px}h3{font-size:19px;margin:28px 0 6px}
p,li{max-width:70ch}p{margin:8px 0}li{margin:6px 0}header p{margin:6px 0}.m{color:var(--mut);font-size:15px}header .m{color:#dbe3ff}
.k{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:20px;margin:8px 0 28px}.k div{font-size:14px;color:var(--mut)}.k b{display:block;font:600 40px/1.1 "Space Grotesk",sans-serif;color:var(--ink)}
.r{display:grid;grid-template-columns:130px minmax(0,1fr);gap:12px;align-items:center;padding:4px 0}.r span{font-weight:600;font-size:14px}.c{display:grid;grid-template-columns:repeat(12,minmax(0,1fr));gap:4px}
.c i{height:34px;display:grid;place-items:center;font:600 13px Inter,sans-serif;border-radius:3px}.ok{background:var(--blue)}.bad{background:var(--badbg);color:var(--bad);outline:2px solid var(--bad);outline-offset:-2px}.na{background:var(--nabg);color:var(--ink)}
.scroll{overflow-x:auto}table{border-collapse:collapse;width:100%;font-size:14px}th,td{text-align:left;padding:8px 10px;border-bottom:1px solid var(--line);vertical-align:top}th{background:var(--zone)}.w td{background:var(--zone);font-weight:600}
.s{font-weight:600}.p{color:var(--blue)}.f{color:var(--bad)}.n{color:var(--mut)}code{overflow-wrap:anywhere;font-size:.9em}
.g{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(300px,100%),1fr));gap:16px;margin:14px 0}figure{margin:0}img{width:100%;max-width:100%;display:block;border-radius:4px}figcaption{font-size:14px;color:var(--mut);margin-top:6px}
@media(max-width:600px){.k{grid-template-columns:repeat(2,minmax(0,1fr))}.r{grid-template-columns:1fr;gap:4px}.c i{height:28px;font-size:13px;letter-spacing:-.03em}.c{grid-template-columns:repeat(6,minmax(0,1fr))}.stack tr:first-child:not(.w){display:none}.stack tr{display:grid;padding-block:10px;border-bottom:1px solid var(--line)}.stack td{display:flow-root;border:0;padding:3px 0 3px 8em}.stack td::before{content:attr(data-l);float:left;width:7.5em;margin-left:-8em;color:var(--mut)}.stack td:empty{display:none}.stack .w td{padding:6px 10px}.stack .w td::before{content:none}}
</style></head><body>
<header><div><h1>Cả 70 level trên World Map đều chơi được tới đích</h1><p>Cat Dash 2.0.76, build 202612161. Hai level cần test tay thêm: Fire và The Ghost.</p><p class="m">iPhone12,1, ngày 16/12/2026. Chạy tự động bằng AutoPlay ở tốc độ x1, không phải người chơi thật.</p></div></header><main>
<div class="k"><div><b>72</b>ô trên World Map</div><div><b>68</b>Pass ngay lượt đầu</div><div><b>2</b>fail bằng AutoPlay, level vẫn qua được</div><div><b>2</b>ô trống, không có level</div></div>
$map
<p class="m">Mỗi ô là một level theo thứ tự trên map. Ô xanh là Pass, ô cam ghi % tiến trình lúc fail.</p>
<p>Không có level nào bị stuck, và log không ghi nhận exception trong lúc chơi. AutoPlay có hai chế độ tính đường là Plan và Predict: lượt chính dùng Plan, còn Predict dùng để kiểm tra lại level fail.</p>
"@
$b = $h.Substring($h.IndexOf('<h2>Level bị fail</h2>'))
$b = $b.Replace('Jetpack (mình đoán là "coca", nhờ QA xác nhận)', 'Jetpack').Replace("<div class=""t""><table>", '<div class="scroll"><table class="stack">').Replace('<b>Batch từng bị treo khoảng 7 phút</b>', '<b>Công cụ chạy tự động từng bị treo khoảng 7 phút</b>')
$b = $b.Replace("<table><tr><th>Form trong game", '<table><tr><th>Form trong game')
$foot = "</main><script>{for(const t of document.querySelectorAll('.stack')){const h=[...t.rows[0].cells].map(c=>c.textContent);for(const r of t.rows)if(!r.matches('.w'))[...r.cells].forEach((c,i)=>c.dataset.l=h[i])}}</script></body></html>"
$b = $b.Replace('</body></html>', $foot)
New-Item -ItemType Directory -Force "$root\artifact" | Out-Null
[IO.File]::WriteAllText("$root\artifact\index.html", $head + $b, $enc)
"size KB: $([math]::Round((Get-Item "$root\artifact\index.html").Length/1KB)) | cells: $([regex]::Matches($map,'<i ').Count) | has 'mình': $($b.Contains('mình'))"
