$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$media=Get-Content medios.txt -Encoding UTF8|ConvertFrom-Csv -Delimiter '|' -Header section,name,url
$rows=foreach($m in $media){
$s=[IO.File]::ReadAllText("$pwd\.cache\$($m.name).tmp")
if($s.Contains([char]65533)){$s=[Text.Encoding]::GetEncoding(1252).GetString([IO.File]::ReadAllBytes("$pwd\.cache\$($m.name).tmp"))}
$seen=@{}
$base=[uri]$m.url
$rss=$s -match '<item\b'
if($rss){$matchesList=[regex]::Matches($s,'(?is)<item\b.*?</item>')}
else{$s=$s -replace '(?is)<(script|style|svg)\b.*?</\1>',''
$matchesList=[regex]::Matches($s,'(?is)<a\s[^>]*?\bhref\s*=\s*["'']([^"'']+)["''][^>]*>(.*?)</a>')}
foreach($a in $matchesList){
$date=''
if($rss){
$t=[regex]::Match($a.Value,'(?is)<title>(.*?)</title>').Groups[1].Value -replace '<!\[CDATA\[|\]\]>',''
$u=[regex]::Match($a.Value,'(?is)<link>(.*?)</link>').Groups[1].Value -replace '<!\[CDATA\[|\]\]>',''
$date=[regex]::Match($a.Value,'(?is)<pubDate>(.*?)</pubDate>').Groups[1].Value
}else{$u=$a.Groups[1].Value;$t=$a.Groups[2].Value
$h=[regex]::Match($t,'(?is)<h[1-5]\b[^>]*>(.*?)</h[1-5]>')
if($h.Success){$t=$h.Groups[1].Value}}
$t=([Net.WebUtility]::HtmlDecode(($t -replace '<[^>]+>',' ')) -replace '\s+',' ').Trim()
if($t.Length -lt 35 -or $t.Length -gt 205 -or $u.Length -lt 15){continue}
try{$uri=[uri]::new($base,$u)}catch{continue}
if($uri.Scheme -ne 'https' -or ($uri.Host -ne $base.Host -and !$rss -and !$uri.Host.EndsWith('.'+($base.Host -replace '^www\.',''))) -or $uri.Host -match 'elpais' -or $uri.AbsolutePath.Length -lt 14){continue}
$link=$uri.GetLeftPart([UriPartial]::Path)
if($seen[$link]){continue}
$seen[$link]=1
[pscustomobject]@{s=$m.section;n=$m.name;t=$t;u=$link;d=$date}
if($seen.Count -ge 60){break}
}
Write-Host "$($m.name) $($seen.Count)"
}
$rows|ConvertTo-Json -Compress|Set-Content .cache/rows.json -Encoding UTF8
