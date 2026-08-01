#!/bin/bash
# ============================================================
#  Claude Code + FREEMODEL (Fable 5) — perfil paralelo
#  Aponta direto para https://cc.freemodel.dev (Anthropic-format)
#  Independente do OmniRoute (localhost:20128)
#  Uso:  ./claude-freemodel.sh   (ou: bash claude-freemodel.sh)
# ============================================================
export ANTHROPIC_API_KEY="fe_oa_aa1eb37f2e3d6622152f4ab0953df6e3e524886f4c8b68c1"
export ANTHROPIC_AUTH_TOKEN="fe_oa_aa1eb37f2e3d6622152f4ab0953df6e3e524886f4c8b68c1"
export ANTHROPIC_BASE_URL="https://cc.freemodel.dev"
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC="1"
export ANTHROPIC_MODEL="claude-fable-5"
export ANTHROPIC_DEFAULT_OPUS_MODEL="claude-fable-5"
export ANTHROPIC_DEFAULT_SONNET_MODEL="claude-sonnet-5"
export ANTHROPIC_DEFAULT_HAIKU_MODEL="claude-haiku-4-5-20251001"
export ANTHROPIC_SMALL_FAST_MODEL="claude-haiku-4-5-20251001"

claude --settings "$HOME/.claude/settings-freemodel.json" "$@"
