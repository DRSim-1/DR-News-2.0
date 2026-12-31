$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$null=New-Item -Type Directory -Force .cache
$fake=foreach($s in 'co','world'){
foreach($n in 'Radio Azul','Canal Verde','Canal Verde'){
[pscustomobject]@{s=$s;n=$n;t="Astrónomos descubren cometa violeta en el observatorio";u="https://example.org/$s/$n";d=''}
}}
$fake|ConvertTo-Json|Set-Content .cache/ficticias.json -Encoding UTF8
& .\agrupar.ps1 .cache/ficticias.json .cache/resultado.json
$res=Get-Content .cache/resultado.json -Raw -Encoding UTF8|ConvertFrom-Json
if($res.Count -ne 2 -or $res[0].c -ne 2 -or $res[1].c -ne 2){throw 'Error al agrupar'}
# Mismos nombres y país, dos acciones independientes y una nota de contexto.
$headlines=@(
 'Ana Torres y Luis Vega inauguran hospital regional en Perú',
 'En Perú Ana Torres y Luis Vega inauguran hospital regional',
 'Ana Torres y Luis Vega firman acuerdo ferroviario en Perú',
 'En Perú firman acuerdo ferroviario Ana Torres y Luis Vega',
 'Quiénes son Ana Torres y Luis Vega y cómo llegaron al poder en Perú'
)
$sample=for($j=0;$j -lt $headlines.Count;$j++){
[pscustomobject]@{s='world';n="Medio $j";t=$headlines[$j];u="https://example.org/$j";d=''}
}
$sample|ConvertTo-Json|Set-Content .cache/actores.json -Encoding UTF8
& .\agrupar.ps1 .cache/actores.json .cache/eventos.json
$events=Get-Content .cache/eventos.json -Raw -Encoding UTF8|ConvertFrom-Json
$pairs=@($events|ForEach-Object {($_.items.n|Sort-Object) -join ','})
if($events.Count -ne 2 -or 'Medio 0,Medio 1' -notin $pairs -or 'Medio 2,Medio 3' -notin $pairs){throw 'Se mezclaron hechos y protagonistas'}
$original=Get-Content edicion.js -Raw -Encoding UTF8
$data=($original.Trim() -replace '^window.edicion = ','').TrimEnd(';')|ConvertFrom-Json
foreach($s in 'co','world'){
$list=@($data.stories|Where-Object s -eq $s)
if($list.Count -ne 10){throw 'Cantidad incorrecta'}
$last=100
foreach($a in $list){
if($a.items.Count -gt $last -or $a.items.Count -ne @($a.items.n|Sort-Object -Unique).Count){throw 'Error de cobertura'}
$last=$a.items.Count
if($a.lead.u -notin $a.items.u){throw 'Falta fuente principal'}
foreach($i in $a.items){
if($i.u -notmatch '^https://' -or $i.u -match '://[^/]*elpais'){throw 'Fuente incorrecta'}
if($i.d){$null=[datetime]::ParseExact($i.d,'yyyy-MM-dd',[cultureinfo]::InvariantCulture)}
}
}
}
if(!(Test-Path .cache/rows.json)){$fake|ConvertTo-Json|Set-Content .cache/rows.json -Encoding UTF8}
Copy-Item edicion.js .cache/control.js -Force
$failed=$false
try{& .\guardar.ps1 .cache/resultado.json .cache/control.js}catch{$failed=$true}
if(!$failed -or (Get-Content .cache/control.js -Raw -Encoding UTF8) -ne $original){throw 'Fallo al conservar la edición'}
Write-Host 'OK: agrupación de sucesos nuevos, conteos, enlaces, fechas y rechazo de ediciones incompletas.'
