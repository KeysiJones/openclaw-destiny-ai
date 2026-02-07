# OpenClaw - Upload para VPS (PowerShell)
$ErrorActionPreference = "Stop"

# Configuração Padrão
$DEFAULT_DEST = "/root/openclaw-destiny-ai"
$SSH_USER = "root"

Clear-Host
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  OpenClaw - Upload para VPS"
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Obter IP da VPS
do {
    $VPS_IP = Read-Host "IP da VPS"
    if ([string]::IsNullOrWhiteSpace($VPS_IP)) {
        Write-Host "O IP não pode ser vazio." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($VPS_IP))

# 2. Caminho de Destino
Write-Host ""
$DEST_PATH = Read-Host "Caminho destino na VPS [$DEFAULT_DEST]"
if ([string]::IsNullOrWhiteSpace($DEST_PATH)) {
    $DEST_PATH = $DEFAULT_DEST
}

# Remove barra final se houver
if ($DEST_PATH.EndsWith("/")) {
    $DEST_PATH = $DEST_PATH.Substring(0, $DEST_PATH.Length - 1)
}

# 3. Selecionar Pastas
Write-Host ""
Write-Host "Pastas disponíveis para upload:"
Write-Host "  1) .openclaw"
Write-Host "  2) workspace"
Write-Host "  3) Todas"

$CHOICE = Read-Host "Escolha (1-3)"
$UPLOAD_OPENCLAW = $false
$UPLOAD_WORKSPACE = $false

switch ($CHOICE) {
    "1" { $UPLOAD_OPENCLAW = $true }
    "2" { $UPLOAD_WORKSPACE = $true }
    "3" { $UPLOAD_OPENCLAW = $true; $UPLOAD_WORKSPACE = $true }
    Default { Write-Host "Opção inválida." -ForegroundColor Red; Start-Sleep -Seconds 2; exit }
}

# 4. Verificar .env
Write-Host ""
$SEND_ENV = Read-Host "Enviar também o arquivo .env? (s/N)"
$DO_SEND_ENV = ($SEND_ENV -match "^[sS]$")

# 5. Resumo
Write-Host ""
Write-Host "--- Resumo do upload ---" -ForegroundColor Cyan
Write-Host "  VPS:     $SSH_USER@$VPS_IP"
Write-Host "  Destino: $DEST_PATH"
Write-Host "  Itens a enviar:"
if ($UPLOAD_OPENCLAW) { Write-Host "    - .openclaw" -ForegroundColor Green }
if ($UPLOAD_WORKSPACE) { Write-Host "    - workspace" -ForegroundColor Green }
if ($DO_SEND_ENV) { Write-Host "    - .env" -ForegroundColor Green }
Write-Host ""

$CONFIRM = Read-Host "Confirmar upload? (s/N)"
if ($CONFIRM -notmatch "^[sS]$") {
    Write-Host "Upload cancelado." -ForegroundColor Yellow
    exit
}

# 6. Execução
Write-Host ""
Write-Host "Preparando diretório na VPS..." -ForegroundColor Cyan
ssh $SSH_USER@$VPS_IP "mkdir -p '$DEST_PATH'"

if ($LASTEXITCODE -ne 0) {
    Write-Host "Erro ao conectar na VPS. Verifique IP e acesso SSH." -ForegroundColor Red
    exit
}

# Função de Upload
function Upload-Item ($LocalPath, $RemotePath) {
    if (Test-Path $LocalPath) {
        Write-Host "Enviando $LocalPath..." -ForegroundColor Cyan
        scp -r $LocalPath "${SSH_USER}@${VPS_IP}:${RemotePath}/"
    } else {
        Write-Host "Aviso: $LocalPath não encontrado localmente." -ForegroundColor Yellow
    }
}

if ($UPLOAD_OPENCLAW) { Upload-Item ".openclaw" $DEST_PATH }
if ($UPLOAD_WORKSPACE) { Upload-Item "workspace" $DEST_PATH }
if ($DO_SEND_ENV) { Upload-Item ".env" $DEST_PATH }

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Upload concluído com sucesso!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Read-Host "Pressione Enter para sair..."
