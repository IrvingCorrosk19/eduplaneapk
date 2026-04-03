# Script para ejecutar la app Flutter en el dispositivo Android conectado

Write-Host "`n=== SchoolManager ID Scanner - Ejecutar en Celular ===" -ForegroundColor Cyan
Write-Host ""

# Verificar dispositivos
Write-Host "Verificando dispositivos conectados..." -ForegroundColor Yellow
flutter devices

Write-Host "`n¿Aparece tu dispositivo Android en la lista? (S/N): " -ForegroundColor Green -NoNewline
$respuesta = Read-Host

if ($respuesta -eq "S" -or $respuesta -eq "s") {
    Write-Host "`nEjecutando la app en tu dispositivo..." -ForegroundColor Green
    flutter run
} else {
    Write-Host "`n⚠️  El dispositivo no está conectado o no tiene USB debugging habilitado." -ForegroundColor Red
    Write-Host "`nSigue estos pasos:" -ForegroundColor Yellow
    Write-Host "1. Configuración > Acerca del teléfono > Toca 7 veces en 'Número de compilación'" -ForegroundColor White
    Write-Host "2. Configuración > Opciones de desarrollador > Activa 'Depuración USB'" -ForegroundColor White
    Write-Host "3. Conecta el cable USB y acepta 'Permitir depuración USB'" -ForegroundColor White
    Write-Host "`nLuego ejecuta este script de nuevo." -ForegroundColor Cyan
}
