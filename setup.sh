#!/bin/bash
# ============================================
# OpenClaw Clean Setup (Linux/Mac)
# ============================================

set -e

echo "🦞 OpenClaw - Setup Inicial"
echo "=========================="
echo ""

# Verificar Docker
if ! docker info &> /dev/null; then
    echo "🐳 Docker não está rodando..."
    if command -v systemctl &> /dev/null; then
        sudo systemctl start docker
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        open -a Docker
        sleep 60
    fi
    
    if ! docker info &> /dev/null; then
        echo "❌ Inicie o Docker e tente novamente."
        exit 1
    fi
    echo "✅ Docker OK!"
fi

# Configurar .env
if [ ! -f .env ]; then
    echo "📋 Configurando variáveis de ambiente..."
    cp .env.example .env
    
    # Gerar Token Seguro
    if command -v uuidgen &> /dev/null; then
        TOKEN=$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-')
    else
        TOKEN=$(cat /proc/sys/kernel/random/uuid | tr -d '-')
    fi
    
    sed "s/OPENCLAW_GATEWAY_TOKEN=/OPENCLAW_GATEWAY_TOKEN=$TOKEN/" .env > .env.tmp && mv .env.tmp .env
    echo "✅ Token de segurança gerado."
fi

# Build e Start
echo "🔨 Construindo container..."
docker compose build openclaw

echo "🚀 Iniciando serviços..."
docker compose up -d openclaw

echo "⏳ Aguardando inicialização (15s)..."
sleep 15

# Configurar Token
echo "⚙️  Aplicando configurações..."
set -a
[ -f .env ] && . ./.env
set +a

docker compose run --rm openclaw node dist/index.js config set gateway.auth.token "$OPENCLAW_GATEWAY_TOKEN"
docker compose run --rm openclaw node dist/index.js config set gateway.mode local

echo ""
echo "✅ Setup Completo!"
echo "📊 Dashboard: http://localhost:18790"
echo ""
echo "👉 Para conectar canais: docker compose run --rm openclaw node dist/index.js channels login"
echo ""
