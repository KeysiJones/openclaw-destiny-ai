@echo off
REM Wrapper OpenClaw CLI para Windows
REM Exemplo: claw channels login

docker compose run --rm openclaw node dist/index.js %*
