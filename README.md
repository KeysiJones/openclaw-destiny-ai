# OpenClaw Clean Instance

Este repositório contém uma infraestrutura Docker pronta para produção para rodar uma instância "Factory Default" do OpenClaw.

## O Que é "Instalação Limpa"?

- **Zero Conteúdo Pré-definido**: Não há persona (`SOUL.md`), agentes ou conhecimento pré-carregado.
- **Autonomia**: O OpenClaw irá gerar seus próprios arquivos padrão ou você pode começar do zero.
- **Persistência Robusta**: Tudo o que o robô criar ou aprender será salvo na pasta `./workspace` e estará lá mesmo se o container for destruído.
- **Segurança**: Roda com container seguro e tokens gerados automaticamente.
- **Backup Automático**: Inclui sistema "sidecar" que faz backup diário.

## Início Rápido

1. **Rode o Setup**:
   - **Windows**: Duplo-clique em `setup.bat`
   - **Linux/Mac**: Execute `chmod +x setup.sh && ./setup.sh`

2. **Acesse**:
   - Dashboard: http://localhost:18790

3. **Configure**:
   - Conecte seus canais (WhatsApp/Telegram) usando o facilitador CLI:
     ```bash
     ./claw channels login
     ```

## Ferramentas (CLI Facilitado)

Para não precisar digitar comandos longos do Docker, use o script `claw`:

- **Linux/Mac**: `./claw [comando]`
- **Windows**: `claw [comando]`

Exemplos:
Exemplos Úteis:
- `./claw config` (Assistente interativo de configuração)
- `./claw channels login` (Conectar WhatsApp/Telegram)
- `./claw channels status` (Ver status das conexões)
- `./claw pairing approve whatsapp [CODIGO]` (Aprovar pareamento de novo contato)
- `./claw config list` (Ver todas as configurações)

## Como Atualizar

O OpenClaw recebe melhorias frequentes. Para atualizar sua instância para a última versão:

1. **Linux/Mac**: 
   ```bash
   chmod +x update.sh && ./update.sh
   ```

2. **Windows**: 
   - Execute `update.bat`

Isso irá baixar o código mais recente, reconstruir o container e reiniciar o serviço mantendo seus dados na pasta `workspace`.

## Estrutura

```
/
├── backpus/           # Backups automáticos diários (retém 7 dias)
├── workspace/         # AQUI fica a memória do seu robô (vazio inicialmente)
├── .env               # Seus tokens (gerado automaticamente)
└── docker-compose.yml # Infraestrutura
```

## Ferramentas Inclusas

- `setup.bat/sh`: Instalação automática.
- `verify-persistence.bat/sh`: Testa se o robô consegue escrever no disco local.
- `backup-daemon.sh`: O "robô do backup" que trabalha em segundo plano.

## Documentação Técnica
Para detalhes da arquitetura: [Arquitetura e Setup](docs/ARCHITECTURE_AND_SETUP.md)
