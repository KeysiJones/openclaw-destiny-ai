@echo off
setlocal EnableDelayedExpansion

echo.
echo [OpenClaw - Atualizacao]
echo ========================
echo.

echo [.] Parando servicos...
docker compose down

echo [.] Limpando cache antigo...
docker builder prune -f

echo [.] Baixando e reconstruindo (no-cache)...
docker compose build --no-cache openclaw

echo [.] Iniciando nova versao...
docker compose up -d openclaw

echo.
echo [OK] Atualizado com sucesso!
echo.
pause
