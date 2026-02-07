#!/bin/bash
# =============================================================
# OpenClaw - Upload de pastas ignoradas (.gitignore) para VPS
# =============================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
FOLDERS=(".openclaw" "workspace")
DEFAULT_DEST="/root/openclaw-destiny-ai"
SSH_USER="root"

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  OpenClaw - Upload para VPS${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

# --- IP da VPS ---
read -p "$(echo -e "${YELLOW}IP da VPS: ${NC}")" VPS_IP

if [[ -z "$VPS_IP" ]]; then
    echo -e "${RED}Erro: IP não pode ser vazio.${NC}"
    exit 1
fi

# --- Caminho destino na VPS ---
echo -e "${YELLOW}Caminho destino na VPS ${NC}[${GREEN}${DEFAULT_DEST}${NC}]: "
read -p "" DEST_PATH

if [[ -z "$DEST_PATH" ]]; then
    DEST_PATH="$DEFAULT_DEST"
fi

# Remove barra final se houver (exceto quando é apenas "/")
if [[ "$DEST_PATH" != "/" ]]; then
    DEST_PATH="${DEST_PATH%/}"
fi

# --- Selecionar pastas ---
echo ""
echo -e "${CYAN}Pastas disponíveis para upload:${NC}"
for i in "${!FOLDERS[@]}"; do
    FOLDER="${FOLDERS[$i]}"
    if [[ -d "$SCRIPT_DIR/$FOLDER" ]]; then
        SIZE=$(du -sh "$SCRIPT_DIR/$FOLDER" 2>/dev/null | cut -f1)
        echo -e "  ${GREEN}$((i+1)))${NC} $FOLDER ${YELLOW}($SIZE)${NC}"
    else
        echo -e "  ${RED}$((i+1)))${NC} $FOLDER (não encontrada)"
    fi
done
echo -e "  ${GREEN}$((${#FOLDERS[@]}+1)))${NC} Todas"
echo ""

read -p "$(echo -e "${YELLOW}Escolha (1-$((${#FOLDERS[@]}+1))): ${NC}")" CHOICE

SELECTED=()
if [[ "$CHOICE" -eq $((${#FOLDERS[@]}+1)) ]]; then
    SELECTED=("${FOLDERS[@]}")
elif [[ "$CHOICE" -ge 1 && "$CHOICE" -le ${#FOLDERS[@]} ]]; then
    SELECTED=("${FOLDERS[$((CHOICE-1))]}")
else
    echo -e "${RED}Opção inválida.${NC}"
    exit 1
fi

# --- Verificar se .env também deve ir ---
echo ""
if [[ -f "$SCRIPT_DIR/.env" ]]; then
    read -p "$(echo -e "${YELLOW}Enviar também o arquivo .env? (s/N): ${NC}")" SEND_ENV
    if [[ "$SEND_ENV" =~ ^[sS]$ ]]; then
        SELECTED+=(".env")
    fi
fi

# --- Resumo ---
echo ""
echo -e "${CYAN}--- Resumo do upload ---${NC}"
echo -e "  VPS:     ${GREEN}${SSH_USER}@${VPS_IP}${NC}"
echo -e "  Destino: ${GREEN}${DEST_PATH}${NC}"
echo -e "  Itens:"
for item in "${SELECTED[@]}"; do
    echo -e "    - ${GREEN}${item}${NC}"
done
echo ""

read -p "$(echo -e "${YELLOW}Confirmar upload? (s/N): ${NC}")" CONFIRM
if [[ ! "$CONFIRM" =~ ^[sS]$ ]]; then
    echo -e "${RED}Upload cancelado.${NC}"
    exit 0
fi

# --- Garantir diretório destino existe ---
echo ""
echo -e "${CYAN}Preparando diretório na VPS...${NC}"
ssh "${SSH_USER}@${VPS_IP}" "mkdir -p '${DEST_PATH}'"

# --- Upload via rsync (fallback: scp) ---
ERRORS=0
for item in "${SELECTED[@]}"; do
    SRC="$SCRIPT_DIR/$item"

    if [[ ! -e "$SRC" ]]; then
        echo -e "${RED}  Ignorando ${item} (não existe)${NC}"
        continue
    fi

    echo -e "${CYAN}Enviando ${item}...${NC}"

    if command -v rsync &>/dev/null; then
        rsync -avz --progress "$SRC" "${SSH_USER}@${VPS_IP}:${DEST_PATH}/" || {
            echo -e "${RED}  Falha no rsync para ${item}${NC}"
            ERRORS=$((ERRORS+1))
            continue
        }
    else
        scp -r "$SRC" "${SSH_USER}@${VPS_IP}:${DEST_PATH}/" || {
            echo -e "${RED}  Falha no scp para ${item}${NC}"
            ERRORS=$((ERRORS+1))
            continue
        }
    fi

    echo -e "${GREEN}  ${item} enviado com sucesso.${NC}"
done

# --- Resultado final ---
echo ""
if [[ $ERRORS -eq 0 ]]; then
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  Upload concluído com sucesso!${NC}"
    echo -e "${GREEN}========================================${NC}"
else
    echo -e "${YELLOW}========================================${NC}"
    echo -e "${YELLOW}  Upload concluído com ${RED}${ERRORS} erro(s)${NC}"
    echo -e "${YELLOW}========================================${NC}"
    exit 1
fi
