@echo off
setlocal EnableDelayedExpansion

echo.
echo [OpenClaw - Setup Inicial]
echo ==========================
echo.

REM Docker Check
docker info >nul 2>&1
if !errorlevel! neq 0 (
    echo [!] Docker nao esta rodando. Iniciando...
    start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    timeout /t 60 /nobreak >nul
    
    docker info >nul 2>&1
    if !errorlevel! neq 0 (
        echo [X] Falha ao iniciar Docker.
        pause
        exit /b 1
    )
)

REM Environment Setup
if not exist .env (
    echo [i] Criando arquivo .env...
    copy .env.example .env >nul
    
    echo [i] Gerando token...
    for /f "delims=" %%i in ('powershell -Command "[guid]::NewGuid().ToString('N')"') do set TOKEN=%%i
    
    powershell -Command "(Get-Content .env) -replace 'OPENCLAW_GATEWAY_TOKEN=', 'OPENCLAW_GATEWAY_TOKEN=!TOKEN!' | Set-Content .env"
    echo [OK] Token gerado.
    echo.
)

echo [.] Construindo imagem...
docker compose build openclaw

echo [.] Iniciando servicos...
docker compose up -d openclaw

echo [.] Aguardando (15s)...
timeout /t 15 /nobreak >nul

echo [.] Configurando token...
for /f "tokens=2 delims==" %%a in ('findstr "OPENCLAW_GATEWAY_TOKEN" .env') do set TOKEN=%%a
docker compose run --rm openclaw node dist/index.js config set gateway.auth.token "!TOKEN!" >nul 2>&1
docker compose run --rm openclaw node dist/index.js config set gateway.mode local >nul 2>&1

echo.
echo [OK] Setup Completo!
echo [i] Dashboard: http://localhost:18790
echo.
echo Para conectar canais:
echo docker compose run --rm openclaw node dist/index.js channels login
echo.
pause
