$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$mutex=[Threading.Mutex]::new($false,'DRNews2Refresh')
if(!$mutex.WaitOne(0)){throw 'Hay otra consulta en curso.'}
try{
Write-Host 'Consultando medios...'
& .\descargar.ps1
& .\extraer.ps1
& .\agrupar.ps1
Write-Host 'Comprobando fechas...'
& .\fechas.ps1
& .\guardar.ps1
}finally{$mutex.ReleaseMutex();$mutex.Dispose()}
