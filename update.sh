#!/bin/bash
# ============================================
# OpenClaw Update Script
# ============================================

set -e

echo "🦞 OpenClaw - Atualização de Sistema"
echo "===================================="
echo ""

# Parar serviço atual
echo "🛑 Parando serviço atual..."
docker compose down

echo "🔨 Baixando atualizações e reconstruindo..."

# Tentar build normal
if ! docker compose build --no-cache openclaw; then
    echo "⚠️  Falha no build. Tentando recuperação..."
    
    echo "🧹 Limpando sistema Docker..."
    docker system prune -f || true
    
    echo "🔄 Tentando build sem BuildKit..."
    export DOCKER_BUILDKIT=0
    export COMPOSE_DOCKER_CLI_BUILD=0
    
    if ! docker compose build --no-cache openclaw; then
        echo ""
        echo "❌ ERRO AO ATUALIZAR"
        echo "Tente limpar o Docker Desktop (Troubleshoot -> Clean/Purge Data)"
        exit 1
    fi
fi

echo "🚀 Iniciando nova versão..."
docker compose up -d openclaw

echo ""
echo "✅ Atualizado para a última versão!"
echo "📊 Dashboard: http://localhost:18793"
echo ""
