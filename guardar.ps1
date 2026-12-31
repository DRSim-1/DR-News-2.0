param([string]$Source='.cache/dated.json',[string]$Destination='edicion.js')
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$media=Get-Content medios.txt -Encoding UTF8|ConvertFrom-Csv -Delimiter '|' -Header section,name,url
$r=Get-Content .cache/rows.json -Raw -Encoding UTF8|ConvertFrom-Json
$all=Get-Content $Source -Raw -Encoding UTF8|ConvertFrom-Json
$report=foreach($m in $media){
[pscustomobject]@{s=$m.section;n=$m.name;url=$m.url;count=@($r|Where-Object n -eq $m.name).Count}
}
$stories=foreach($s in 'co','world'){
if(@($report|Where-Object {$_.s -eq $s -and $_.count -gt 0}).Count -lt 20){throw "Menos de 20 medios con titulares en $s"}
$list=@($all|Where-Object {$_.s -eq $s -and $_.lead}|Select-Object -First 10)
if($list.Count -ne 10){throw "Faltan noticias en $s"}
foreach($a in $list){
if($a.c -lt 2 -or @($a.items.n|Sort-Object -Unique).Count -ne $a.c -or $a.lead.u -notin $a.items.u){throw 'Cobertura incorrecta'}
foreach($i in $a.items){
if($i.u -notmatch '^https://' -or $i.u -match '://[^/]*elpais' -or ($i.d -and $i.d -notmatch '^\d{4}-\d\d-\d\d$')){throw 'Enlace o fecha incorrectos'}
}
[pscustomobject]@{s=$s;lead=$a.lead;items=$a.items}
}}
if(@($stories.lead.u|Sort-Object -Unique).Count -ne 20){throw 'Hay noticias duplicadas'}
$data=[ordered]@{consulta=(Get-Item .cache/rows.json).LastWriteTime.ToString('o');media=$report;stories=$stories}
$json=$data|ConvertTo-Json -Compress -Depth 6
$null=$json|ConvertFrom-Json
$file=$ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
$tmp="$file.tmp"
[IO.File]::WriteAllText($tmp,"window.edicion = $json;")
if(Test-Path $file){[IO.File]::Replace($tmp,$file,"$pwd\.cache\anterior.tmp")}else{[IO.File]::Move($tmp,$file)}
Write-Host 'Edicion verificada: 10 noticias de Colombia y 10 del mundo.'
