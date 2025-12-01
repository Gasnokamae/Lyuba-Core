# Script de reinicio del servidor Lyuba-Core
# Este script mata cualquier proceso Node.js y reinicia el servidor Vite

Write-Host "=================================" -ForegroundColor Cyan
Write-Host "  Lyuba-Core Server Restart  " -ForegroundColor Cyan  
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# 1. Detener todos los procesos de Node.js
Write-Host "[1/4] Deteniendo procesos Node.js..." -ForegroundColor Yellow
$nodeProcesses = Get-Process node -ErrorAction SilentlyContinue
if ($nodeProcesses) {
    $nodeProcesses | Stop-Process -Force
    Write-Host "✓ Procesos Node.js detenidos" -ForegroundColor Green
} else {
    Write-Host "✓ No hay procesos Node.js corriendo" -ForegroundColor Green
}

Start-Sleep -Seconds 2

# 2. Verificar que el puerto 3010 este libre
Write-Host "[2/4] Verificando puerto 3010..." -ForegroundColor Yellow
$port3010 = Get-NetTCPConnection -LocalPort 3010 -ErrorAction SilentlyContinue
if ($port3010) {
    Write-Host "⚠ Puerto 3010 aun en uso, limpiando..." -ForegroundColor Yellow
    $processId = $port3010.OwningProcess
    Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
}
Write-Host "✓ Puerto 3010 libre" -ForegroundColor Green

# 3. Verificar que App.tsx este corregido
Write-Host "[3/4] Verificando correccion de App.tsx..." -ForegroundColor Yellow
$appContent = Get-Content "src/App.tsx" -Raw -ErrorAction SilentlyContinue
if ($appContent -match "Plugin registrado.*pluginId") {
    Write-Host "✓ App.tsx corregido correctamente" -ForegroundColor Green
} else {
    Write-Host "⚠ Advertencia: No se pudo verificar App.tsx" -ForegroundColor Yellow
}

# 4. Iniciar el servidor
Write-Host "[4/4] Iniciando servidor Vite..." -ForegroundColor Yellow
Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "  Servidor iniciando en puerto 3010" -ForegroundColor Green
Write-Host "  URL: http://localhost:3010" -ForegroundColor Green  
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

# Ejecutar npm run dev
npm run dev
