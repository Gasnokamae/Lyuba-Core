setup.ps1# Lyuba-Core Setup Script
# Este script automatiza la instalación completa de Lyuba-Core

Write-Host "===================================" -ForegroundColor Cyan
Write-Host "   LYUBA-CORE SETUP" -ForegroundColor Cyan
Write-Host "===================================" -ForegroundColor Cyan
Write-Host ""

# Verificar si Node.js está instalado
Write-Host "Verificando Node.js..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js encontrado: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Node.js no encontrado. Por favor instala Node.js desde https://nodejs.org" -ForegroundColor Red
    exit 1
}

# Verificar si Git está instalado
Write-Host "Verificando Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version
    Write-Host "✓ Git encontrado: $gitVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Git no encontrado. Por favor instala Git desde https://git-scm.com" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "NOTA IMPORTANTE:" -ForegroundColor Magenta
Write-Host "Este repositorio actualmente solo contiene el PLAN.txt" -ForegroundColor Magenta  
Write-Host "El código fuente completo se está desarrollando." -ForegroundColor Magenta
Write-Host ""
Write-Host "Para comenzar el desarrollo, necesitas:" -ForegroundColor Yellow
Write-Host "1. Clonar este repositorio" -ForegroundColor White
Write-Host "2. Esperar a que se complete la implementación según PLAN.txt" -ForegroundColor White
Write-Host "3. O contribuir al desarrollo siguiendo las especificaciones del PLAN.txt" -ForegroundColor White
Write-Host ""

$response = Read-Host "¿Deseas clonar el repositorio ahora? (S/N)"

if ($response -eq 'S' -or $response -eq 's') {
    $targetDir = Read-Host "Directorio de destino (por defecto: C:\Dev\Lyuba-Core)"
    if ([string]::IsNullOrWhiteSpace($targetDir)) {
        $targetDir = "C:\Dev\Lyuba-Core"
    }

    Write-Host ""
    Write-Host "Clonando repositorio en: $targetDir" -ForegroundColor Yellow
    
    # Crear directorio padre si no existe
    $parentDir = Split-Path -Parent $targetDir
    if (!(Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    # Clonar el repositorio
    git clone https://github.com/Gasnokamae/Lyuba-Core.git $targetDir

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Repositorio clonado exitosamente" -ForegroundColor Green
        Write-Host ""
        Write-Host "Próximos pasos:" -ForegroundColor Cyan
        Write-Host "1. cd $targetDir" -ForegroundColor White
        Write-Host "2. Lee el archivo PLAN.txt para entender la arquitectura" -ForegroundColor White
        Write-Host "3. Espera actualizaciones con el código implementado" -ForegroundColor White
    } else {
        Write-Host "✗ Error al clonar el repositorio" -ForegroundColor Red
    }
} else {
    Write-Host "Setup cancelado" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Para más información, visita:" -ForegroundColor Cyan
Write-Host "https://github.com/Gasnokamae/Lyuba-Core" -ForegroundColor White
Write-Host ""
