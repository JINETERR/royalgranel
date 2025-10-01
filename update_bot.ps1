# Script para actualizar y reiniciar el bot RoyalGranel
# Uso: .\update_bot.ps1

Write-Host "🔄 Actualizando bot RoyalGranel..." -ForegroundColor Cyan

# Detener contenedor existente si está corriendo
Write-Host "⏹️ Deteniendo contenedor existente..." -ForegroundColor Yellow
docker stop RoyalGranel_Bot_Final 2>$null
docker rm RoyalGranel_Bot_Final 2>$null

# Rebuild de la imagen con nuevo tag
Write-Host "🔨 Construyendo nueva imagen..." -ForegroundColor Yellow
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$imageTag = "royalgranel-bot:v$timestamp"

docker build -t $imageTag -f ./RoyalGranel/docker/Dockerfile ./RoyalGranel

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Imagen construida exitosamente: $imageTag" -ForegroundColor Green
    
    # Crear y ejecutar nuevo contenedor
    Write-Host "🚀 Iniciando nuevo contenedor..." -ForegroundColor Yellow
    docker run -d --name RoyalGranel_Bot_Final --restart unless-stopped `
        -e DB_HOST=172.17.0.2 `
        -e DB_PORT=5432 `
        -e DB_USER=postgres `
        -e DB_PASSWORD=password123 `
        -e DB_NAME=MaterialB `
        -e TELEGRAM_BOT_TOKEN=7399267820:AAFK8RE_2X36IZGG6jtIqDgL5_pAED5Bc1o `
        -e ALLOWED_CHAT_ID=-1002726928070 `
        -e ADMIN_GROUP_ID=-1002726928070 `
        -e OUTPUT_DIR=/app/data `
        -e LOG_LEVEL=INFO `
        -e RUNNING_IN_DOCKER=true `
        -e PYTHONUNBUFFERED=1 `
        -p 8000:8000 `
        $imageTag
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Bot iniciado exitosamente!" -ForegroundColor Green
        Write-Host "📊 Verificando estado..." -ForegroundColor Cyan
        Start-Sleep -Seconds 3
        docker logs RoyalGranel_Bot_Final --tail 5
    } else {
        Write-Host "❌ Error al iniciar el contenedor" -ForegroundColor Red
    }
} else {
    Write-Host "❌ Error al construir la imagen" -ForegroundColor Red
}

Write-Host "`n🎯 Comandos útiles:" -ForegroundColor Cyan
Write-Host "  Ver logs: docker logs RoyalGranel_Bot_Final --tail 20" -ForegroundColor Gray
Write-Host "  Ver estado: docker ps" -ForegroundColor Gray
Write-Host "  Detener: docker stop RoyalGranel_Bot_Final" -ForegroundColor Gray