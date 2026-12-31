$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$http=[Net.Http.HttpClient]::new()
$http.Timeout=[TimeSpan]::FromSeconds(22)
$http.DefaultRequestHeaders.UserAgent.ParseAdd('Mozilla/5.0 DRNews/2.0')
$chosen=Get-Content .cache/chosen.json -Raw -Encoding UTF8|ConvertFrom-Json
$media=Get-Content medios.txt -Encoding UTF8|ConvertFrom-Csv -Delimiter '|' -Header section,name,url
$jobs=@{}
foreach($a in $chosen){
foreach($i in ($a.items|Select-Object -First 3)){
if(!$i.d -and ([uri]$i.u).Host -eq ([uri]($media|Where-Object name -eq $i.n).url).Host){$jobs[$i.u]=$http.GetByteArrayAsync($i.u)}
}}
foreach($a in $chosen){
foreach($i in $a.items){
try{
if($i.d){if($i.d -notmatch '\b\d{1,2} [A-Za-z]{3} \d{4}\b'){throw 'Fecha incompleta'};$i.d=[datetimeoffset]::Parse($i.d,[cultureinfo]::InvariantCulture).ToString('yyyy-MM-dd')}
elseif($jobs[$i.u]){
$html=[Text.Encoding]::UTF8.GetString($jobs[$i.u].GetAwaiter().GetResult())
$jobs.Remove($i.u)
$i.d=[regex]::Match($html,'(?i)(?:datePublished|article:published_time|publishdate)["''\s:=]+(?:content=["''])?(\d{4}-\d\d-\d\d)').Groups[1].Value
}
if($i.d){$null=[datetime]::ParseExact($i.d,'yyyy-MM-dd',[cultureinfo]::InvariantCulture)}
}catch{$i.d=''}
}
$lead=$a.items|Where-Object {$_.d -match '^\d{4}-\d\d-\d\d$' -and [datetime]$_.d -ge (Get-Date).Date.AddDays(-3) -and [datetime]$_.d -le (Get-Date).Date.AddDays(1) -and $_.n -notin 'The Guardian','Al Jazeera'}|Sort-Object d -Descending|Select-Object -First 1
if(!$lead){$lead=$a.items|Where-Object {!$_.d -and $_.n -notin 'The Guardian','Al Jazeera'}|Select-Object -First 1}
Write-Host "$($a.c) $($lead.d) $($lead.n) $($lead.t)"
$a|Add-Member NoteProperty lead $lead
}
$http.Dispose()
$chosen|ConvertTo-Json -Depth 6|Set-Content .cache/dated.json -Encoding UTF8
