$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
$http=[Net.Http.HttpClient]::new()
$http.Timeout=[TimeSpan]::FromSeconds(25)
$http.DefaultRequestHeaders.UserAgent.ParseAdd('Mozilla/5.0 (Windows NT 10.0; Win64; x64) DRNews/2.0')
$media=Get-Content medios.txt -Encoding UTF8 | ConvertFrom-Csv -Delimiter '|' -Header section,name,url
$cache=New-Item -ItemType Directory -Force .cache
$jobs=@{}
foreach($m in $media){$jobs[$m.name]=$http.GetByteArrayAsync($m.url)}
foreach($m in $media){
$p=Join-Path $cache ($m.name+'.tmp')
try{$bytes=$jobs[$m.name].GetAwaiter().GetResult();[IO.File]::WriteAllBytes($p,$bytes)}
catch{[IO.File]::WriteAllText($p,'');Write-Warning $m.name}
}
$http.Dispose()
