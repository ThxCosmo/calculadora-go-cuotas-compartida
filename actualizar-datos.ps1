# Regenera datos.json y datos.js (versión publicada) desde los datos que
# la calculadora tiene cargados en el Panel (la PC madre del local).
#
# Uso: doble clic en "Publicar actualizacion.bat", o bien:
#   powershell -NoProfile -ExecutionPolicy Bypass -File actualizar-datos.ps1
$ErrorActionPreference = 'Stop'

$destino = $PSScriptRoot
$panel = Join-Path (Split-Path $destino -Parent) 'Panel-APP\datos\gocuotas.json'

if (-not (Test-Path -LiteralPath $panel)) {
    Write-Host 'No encuentro el archivo de datos del Panel:' $panel -ForegroundColor Red
    exit 1
}

$j = Get-Content -Raw -LiteralPath $panel | ConvertFrom-Json
if (-not $j.stock -or -not $j.celulares) {
    Write-Host 'El archivo del Panel no tiene stock o celulares.' -ForegroundColor Red
    exit 1
}

$fechas = @($j.stock.guardadoEl, $j.celulares.guardadoEl) | Where-Object { $_ }
if (-not $fechas) {
    Write-Host 'El archivo del Panel no tiene fechas de guardado.' -ForegroundColor Red
    exit 1
}
$fechaIso = ($fechas | Sort-Object | Select-Object -Last 1)
$fechaTexto = ([datetime]::Parse($fechaIso)).ToString('dd/MM/yyyy HH:mm')

$fuente = [ordered]@{
    stock            = $j.stock.nombre
    stockFecha       = $j.stock.guardadoEl
    stockArticulos   = $j.stock.articulos.Count
    celulares        = $j.celulares.nombre
    celularesFecha   = $j.celulares.guardadoEl
    celularesArticulos = $j.celulares.articulos.Count
    interes          = $j.interes
}

$obj = [ordered]@{
    fecha      = $fechaIso
    fechaTexto = $fechaTexto
    fuente     = $fuente
    datos      = [ordered]@{
        stock      = $j.stock
        celulares  = $j.celulares
        modelos    = $j.modelos
        interes    = $j.interes
    }
}

$json = $obj | ConvertTo-Json -Depth 30 -Compress
$utf8 = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Join-Path $destino 'datos.json'), $json, $utf8)
[System.IO.File]::WriteAllText((Join-Path $destino 'datos.js'), ("window.DATOS_COMPARTIDOS = " + $json + ";" + "`n"), $utf8)

Write-Host ''
Write-Host 'Datos generados:' -ForegroundColor Green
Write-Host '  Stock:     ' $j.stock.nombre ' (' $j.stock.articulos.Count ' articulos)'
Write-Host '  Celulares: ' $j.celulares.nombre ' (' $j.celulares.articulos.Count ' articulos)'
Write-Host '  Interes:   ' $j.interes '%'
Write-Host '  Modelos:   ' $j.modelos.Count
Write-Host '  Fecha:     ' $fechaTexto
Write-Host ''
