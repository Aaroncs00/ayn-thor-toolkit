<#
.SYNOPSIS
  Puente seguro entre tu PC y la AYN Thor (ADB por USB).
.EXAMPLE
  .\thor.ps1                      Menú
  .\thor.ps1 -Tarea 02            Ejecuta la tarea 02
  .\thor.ps1 -Tarea 04 -Simular   Enseña lo que haría, sin cambiar nada
  .\thor.ps1 -Propio mio.sh       Ejecuta propios\mio.sh tras enseñártelo y pedir permiso
#>
param(
  [string]$Tarea,
  [string]$Propio,
  [switch]$Simular,
  [string]$Adb
)
$ErrorActionPreference = 'Stop'
$Raiz = $PSScriptRoot
$Local = Join-Path $Raiz 'local'
$Informes = Join-Path $Local 'informes'
$Utf8 = New-Object System.Text.UTF8Encoding($false)
New-Item -ItemType Directory -Force $Informes | Out-Null

function Get-Huella([string]$Texto) {
  $sha = [Security.Cryptography.SHA256]::Create()
  try { -join ($sha.ComputeHash($Utf8.GetBytes($Texto)) | ForEach-Object { $_.ToString('x2') }) } finally { $sha.Dispose() }
}

# Se lee una sola vez: lo que se comprueba es exactamente lo que se ejecuta.
function Read-Guion([string]$Ruta) { [IO.File]::ReadAllText($Ruta, $Utf8).Replace("`r`n", "`n") }

function Get-Adb {
  if ($Adb) { return $Adb }
  $propio = Join-Path $Raiz 'platform-tools\adb.exe'
  if (Test-Path $propio) { return $propio }
  $c = Get-Command adb -ErrorAction SilentlyContinue
  if ($c) { return $c.Source }
  throw 'No encuentro adb. Instálalo con: winget install Google.PlatformTools'
}

function Find-Thor {
  $lineas = @(& $script:AdbExe devices | Where-Object { $_ -match '^\S+\s+(device|unauthorized|offline)\s*$' })
  $thor = @()
  foreach ($l in $lineas) {
    $serie, $estado = $l.Trim() -split '\s+'
    if ($estado -eq 'device' -and "$(& $script:AdbExe -s $serie shell getprop ro.product.model)" -match '^AYN Thor') { $thor += $serie }
  }
  if ($thor.Count -gt 1) { throw 'Hay más de una Thor conectada. Deja solo una.' }
  if ($thor.Count -eq 1) { return $thor[0] }
  if ($lineas -match 'unauthorized') { throw 'Acepta el aviso "Permitir depuración USB" en la consola y repite.' }
  throw 'No veo la Thor. Activa la depuración USB, desbloquéala y usa un cable de datos.'
}

# La primera consola queda recordada (solo su huella). Otra distinta pide confirmación.
function Confirm-Consola([string]$Serie) {
  $f = Join-Path $Local 'consola.txt'; $h = Get-Huella $Serie
  if (-not (Test-Path $f)) { [IO.File]::WriteAllText($f, $h, $Utf8); return }
  if ([IO.File]::ReadAllText($f).Trim() -eq $h) { return }
  Write-Host 'Esta NO es la consola de siempre.' -ForegroundColor Yellow
  if ((Read-Host '¿Usarla a partir de ahora? (s/N)') -ne 's') { throw 'Cancelado.' }
  [IO.File]::WriteAllText($f, $h, $Utf8)
}

function Get-HuellasOficiales {
  $t = @{}
  foreach ($l in (Read-Guion (Join-Path $Raiz 'SHA256SUMS')) -split "`n") {
    if ($l -match '^([0-9a-f]{64})  (\S+)$') { $t[$Matches[2]] = $Matches[1] }
  }
  return $t
}

function Get-Oficial([string]$Relativa) {
  $texto = Read-Guion (Join-Path $Raiz $Relativa)
  if ((Get-HuellasOficiales)[$Relativa] -ne (Get-Huella $texto)) {
    throw "$Relativa no coincide con SHA256SUMS. Alguien lo ha cambiado: no lo ejecuto."
  }
  return $texto
}

function Get-Propio([string]$Nombre) {
  if ($Nombre -notmatch '^[\w.-]+\.sh$') { throw 'Escribe solo el nombre de un .sh que esté en la carpeta propios.' }
  $texto = Read-Guion (Join-Path (Join-Path $Raiz 'propios') $Nombre)
  $h = Get-Huella $texto
  $f = Join-Path $Local 'autorizados.txt'
  if ((Test-Path $f) -and ([IO.File]::ReadAllLines($f) -contains $h)) { return $texto }
  Write-Host "`n--- $Nombre ---`n$texto`n--- fin ---" -ForegroundColor DarkGray
  Write-Host "SHA-256: $h"
  if ((Read-Host 'No está autorizado. ¿Lo has leído y quieres ejecutarlo? (s/N)') -ne 's') { throw 'Cancelado.' }
  [IO.File]::AppendAllText($f, "$h`n", $Utf8)
  return $texto
}

function Invoke-Guion([string]$Serie, [string]$Nombre, [string]$Texto) {
  $marca = Get-Date -Format 'yyyy-MM-dd_HHmmss'
  $base = Join-Path $Informes "${marca}_$Nombre"
  $entrada = "$base.tmp"
  $completo = "SIMULAR=$([int][bool]$Simular)`n" + (Get-Oficial 'lib/comun.sh') + "`n" + $Texto
  [IO.File]::WriteAllText($entrada, $completo, $Utf8)
  try {
    $p = Start-Process -FilePath $script:AdbExe -ArgumentList '-s', $Serie, 'shell', 'sh', '-s' -NoNewWindow -Wait -PassThru `
      -RedirectStandardInput $entrada -RedirectStandardOutput "$base.txt" -RedirectStandardError "$base.err"
    $codigo = $p.ExitCode
    Write-Host ([IO.File]::ReadAllText("$base.txt", $Utf8))
    $err = [IO.File]::ReadAllText("$base.err", $Utf8).Trim()
    if ($err) { Write-Host $err -ForegroundColor DarkYellow; [IO.File]::AppendAllText("$base.txt", "`n== ERRORES`n$err`n", $Utf8) }
  } finally { Remove-Item $entrada, "$base.err" -ErrorAction SilentlyContinue }
  $modo = if ($Simular) { 'simulado' } else { 'real' }
  [IO.File]::AppendAllText((Join-Path $Local 'registro.csv'), "$marca,$Nombre,$(Get-Huella $Texto),$modo,$codigo`n", $Utf8)
  $color = if ($codigo -eq 0) { 'Green' } else { 'Red' }
  Write-Host "Terminado (código $codigo). Informe: local\informes\${marca}_$Nombre.txt" -ForegroundColor $color
  $script:Codigo = $codigo
}

$Menu = [ordered]@{
  '01' = 'Diagnóstico de la consola            (solo lee)'
  '02' = 'Auditoría de seguridad               (solo lee)'
  '03' = 'Pantalla: 60 Hz y apagado a 5 min'
  '04' = 'Emuladores: Eden y Dolphin'
  '05' = 'Ocultar carpetas de sistemas vacías'
  '06' = 'Cocoon como pantalla de inicio'
  '07' = 'Instalar GameNative (Steam)'
  '99' = 'Deshacer todos los cambios del kit'
}

function Invoke-Tarea([string]$Id) {
  $Id = $Id.PadLeft(2, '0')
  if (-not $Menu.Contains($Id)) { throw "No existe la tarea $Id." }
  $f = @(Get-ChildItem (Join-Path $Raiz 'tareas') -Filter "${Id}_*.sh")
  if ($f.Count -ne 1) { throw "Debería haber un solo archivo para la tarea $Id." }
  $texto = Get-Oficial "tareas/$($f[0].Name)"
  $serie = Find-Thor
  Confirm-Consola $serie
  Invoke-Guion $serie $f[0].BaseName $texto
}

$script:Codigo = 0
try {
  $script:AdbExe = Get-Adb
  if ($Propio) {
    if ($Simular) { throw 'Los guiones propios no se pueden simular: no sabemos qué hacen.' }
    $texto = Get-Propio $Propio
    $serie = Find-Thor
    Confirm-Consola $serie
    Invoke-Guion $serie ([IO.Path]::GetFileNameWithoutExtension($Propio)) $texto
  } elseif ($Tarea) {
    Invoke-Tarea $Tarea
  } else {
    while ($true) {
      Write-Host "`n  AYN THOR TOOLKIT$(if ($Simular) { '  [SIMULACIÓN]' })" -ForegroundColor Cyan
      foreach ($k in $Menu.Keys) { Write-Host "  $k  $($Menu[$k])" }
      Write-Host '  s   Activar o quitar la simulación'
      Write-Host '  0   Salir'
      $o = "$(Read-Host 'Opción')".Trim()
      if ($o -in '0', '') { break }
      if ($o -eq 's') { $Simular = -not $Simular; continue }
      try { Invoke-Tarea $o } catch { Write-Host $_.Exception.Message -ForegroundColor Red }
    }
  }
} catch {
  Write-Host $_.Exception.Message -ForegroundColor Red
  $script:Codigo = 1
}
exit $script:Codigo
