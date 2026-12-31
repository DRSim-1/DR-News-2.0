param([string]$InputFile='.cache/rows.json',[string]$OutputFile='.cache/chosen.json')
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$r=Get-Content $InputFile -Raw -Encoding UTF8|ConvertFrom-Json
$stop='^(nuevos|nuevas|del|los|las|por|que|con|una|son|hay|ano|fin|asi|mas|sin|sus|les|ese|fue|han|dos|muy|ser|van|nos|dan|tan|aun|ver|mis|esa|tres|dias|era|uno|gran|das|han|asi|tras|para|como|este|esta|estos|estas|entre|desde|contra|hasta|tras|sobre|nuevo|nueva|anos|ante|esto|unos|tambien|hace|dice|primer|todo|otra|tiene|sera|mundo|colombia|como|cuales|donde|quien|diciembre|ultima|hora|vivo|noticias|puede|pais|pero|durante|cuando|porque|despues|segun|pueden|todos|solo|otro|cada|enero|hacia|estados|unidos|gobierno|presidente|menos|muertos|heridos|deja|dejo|video|fotos|personas|detalles|esto|esta|ahora|paso|tiempo|hoy|aqui|estos|elige|mejores|resultados|loteria|sorteo|noticia|informacion|minuto|the|and|with|that|from)$'
$countries='\b(argentina|bolivia|brasil|canadá|chile|china|ecuador|egipto|españa|estados unidos|francia|alemania|india|inglaterra|irán|israel|italia|japón|méxico|panamá|perú|portugal|reino unido|rusia|turquía|ucrania|uruguay|venezuela)\b'
$chosen=foreach($s in 'co','world'){
$index=@{}
$terms=@{}


$selected=@()
foreach($a in $r){
if($a.s -ne $s -or $a.t -match 'â€|https?:|^•|GETTY IMAGES|VER MÁS|^Ahora en:|^Comprobador|^Video \d|Ã|suscríbete|política de privacidad'){continue}
if($s -eq 'co' -and $a.u -match '/(mundo|internacional(es)?|exterior|deportes/futbol-internacional|futbol-internacional|noticias-internacionales)/'){continue}
 $text=$a.t.ToLowerInvariant().Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}',''
# Los nombres propios no bastan como evidencia de un suceso.
$details=@{}
$plain=$a.t.Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}',''
foreach($token in [regex]::Matches($plain,'\b[a-z]{4,}\b')){
if($token.Value -notmatch '^(president|presidente|presidenta|ministro|ministra|alcalde|gobernador|lider|director|senador|mandatario|gobierno|diputado|general|oficial|secretario|equipo|ciudad|capital|region|provincia|departamento|estatal|nacional|internacional|dice|habla|explica|sobre|tema|caso|mensaje|nombre|historia|perfil|claves|poder|politica|pueblo|ciudadanos|actualidad|pais|mundo|hombre|mujer|between|from|presidencia|derecho|nuevos|segundo|primero|tercero|reciente|actual|entrevista|pasado|ayer|semana|medios|reporte|mismo|mismos|otras|otros|publico|publica)$'){$details[$token.Value]=1}
}
$words=@([regex]::Matches($text,'[a-z]{3,}')|ForEach-Object Value|Where-Object {$_ -notmatch $stop}|Select-Object -Unique -First 10|Sort-Object)

$terms[$a.u]=@($words|Where-Object {$details[$_]})
for($i=3;$i -lt $words.Count;$i++){for($j=2;$j -lt $i;$j++){for($h=1;$h -lt $j;$h++){for($l=0;$l -lt $h;$l++){
if(([int]$details[$words[$l]]+[int]$details[$words[$h]]+[int]$details[$words[$j]]+[int]$details[$words[$i]]) -lt 2){continue}
$key="$($words[$l]) $($words[$h]) $($words[$j]) $($words[$i])"
if(!$index[$key]){$index[$key]=@{}}
if(!$index[$key][$a.n]){$index[$key][$a.n]=$a}
}}}}
}
$candidates=foreach($k in $index.Keys){
$set=$index[$k]
if($set.Count -ge 2){[pscustomobject]@{s=$s;k=$k;c=$set.Count;items=@($set.Values)}}
}
foreach($a in ($candidates|Sort-Object @{Expression='c';Descending=$true},k)){

if($s -eq 'co' -and @($a.items|Where-Object {$_.t -match $countries -and $_.t -notmatch 'colombi'}).Count -ge $a.c/2){continue}
$common=@($a.items|ForEach-Object {$terms[$_.u]}|Group-Object|Where-Object Count -ge ($a.c*0.6)|ForEach-Object Name)
$duplicate=$false
foreach($prev in $selected){
$overlap=@($prev.common|Where-Object {$_ -in $common}).Count
$shared=@($prev.k.Split(' ')|Where-Object {$_ -in $a.k.Split(' ')}).Count
if($overlap -ge 2 -or ($overlap -ge 1 -and $shared -ge 3) -or @($prev.items.u|Where-Object {$_ -in $a.items.u}).Count -ge 1){$duplicate=$true;break}
}
if($duplicate){continue}
$a.items=@($a.items|Sort-Object n)
if($s -eq 'co' -and @($a.items|Where-Object {$_.u -match '/(deportes|futbol|sports)/|-internacional/|/revista-vea/' -and $_.t -notmatch 'colombi'}).Count -ge $a.c/2){continue}
$a|Add-Member NoteProperty common $common
$selected+=$a
if($selected.Count -eq 12){break}
}
$selected
}
$chosen|ConvertTo-Json -Depth 5|Set-Content $OutputFile -Encoding UTF8
$chosen|ForEach-Object {Write-Host "$($_.c) $($_.k)"}
