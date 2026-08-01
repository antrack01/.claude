@echo off
REM ============================================================
REM  Claude Code + FREEMODEL (Fable 5) — perfil paralelo
REM  Aponta direto para https://cc.freemodel.dev (Anthropic-format)
REM  Independente do OmniRoute (localhost:20128)
REM  Uso:  claude-freemodel  (ou: claude-freemodel "sua mensagem")
REM ============================================================
set ANTHROPIC_API_KEY=fe_oa_aa1eb37f2e3d6622152f4ab0953df6e3e524886f4c8b68c1
set ANTHROPIC_AUTH_TOKEN=fe_oa_aa1eb37f2e3d6622152f4ab0953df6e3e524886f4c8b68c1
set ANTHROPIC_BASE_URL=https://cc.freemodel.dev
set CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
set ANTHROPIC_MODEL=claude-fable-5
set ANTHROPIC_DEFAULT_OPUS_MODEL=claude-fable-5
set ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-5
set ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-haiku-4-5-20251001
set ANTHROPIC_SMALL_FAST_MODEL=claude-haiku-4-5-20251001

claude --settings "%USERPROFILE%\.claude\settings-freemodel.json" %*
