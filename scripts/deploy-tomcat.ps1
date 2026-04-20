# deploy-tomcat.ps1
# Compilar y desplegar Grain Store en Tomcat
# Uso: .\deploy-tomcat.ps1 -TomcatPath "C:\apache-tomcat-10.x"

param(
    [string]$TomcatPath = "C:\apache-tomcat-10.1"
)

Write-Host "🌾 Grain Store - Deploy Script" -ForegroundColor Green

# 1. Compilar con Maven
Write-Host "`n📦 Compilando proyecto..." -ForegroundColor Cyan
mvn clean package -DskipTests
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error al compilar" -ForegroundColor Red
    exit 1
}

# 2. Copiar WAR a Tomcat
$warSource = "target\grain-store-web.war"
$warDest   = "$TomcatPath\webapps\grain-store-web.war"

if (Test-Path $warSource) {
    Copy-Item $warSource $warDest -Force
    Write-Host "✅ WAR copiado a: $warDest" -ForegroundColor Green
} else {
    Write-Host "❌ No se encontró el WAR en: $warSource" -ForegroundColor Red
    exit 1
}

Write-Host "`n✅ Deploy completado!" -ForegroundColor Green
Write-Host "   Accede en: http://localhost:8080/grain-store-web" -ForegroundColor Yellow
