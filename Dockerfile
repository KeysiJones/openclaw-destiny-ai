# Dockerfile para Instalação Limpa do OpenClaw
# Baseado em Debian/Node para compatibilidade máxima

FROM node:22-slim

# Instalar dependências de sistema
RUN apt-get update && apt-get install -y \
    git \
    cmake \
    make \
    g++ \
    python3 \
    ffmpeg \
    jq \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Instalar pnpm (gerenciador de pacotes rápido)
RUN npm install -g pnpm

# Diretório da aplicação
WORKDIR /app

# Clonar OpenClaw (Branch principal)
RUN git clone --depth 1 https://github.com/openclaw/openclaw.git .

# Instalar dependências
RUN npm install

# Build da aplicação
RUN npm run build

# Preparar diretório de persistência
RUN mkdir -p /root/.openclaw/workspace

# Executar como root para garantir acesso ao bind mount no Windows/Linux
USER root

# Porta do Control UI
EXPOSE 18789

# Comando de entrada padrão
CMD ["node", "dist/index.js", "gateway", "start"]
