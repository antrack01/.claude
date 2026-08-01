---
name: freemodel-fable5-paralelo
description: "Perfil paralelo Claude Code + freemodel.dev (Fable 5) criado 31/Jul/2026 — endpoint cc.freemodel.dev, independente do OmniRoute"
metadata: 
  node_type: memory
  type: project
  originSessionId: 429df28a-a731-4046-ae7a-4bb9707a5cb6
  modified: 2026-07-31T02:19:17.505Z
---

# Freemodel.dev Fable 5 — perfil paralelo ao OmniRoute (31/Jul/2026)

## Problema
Usuário cadastrou API freemodel.dev no OmniRoute, mas ao usar `fmd/gpt-5.5` ou `fmd/gpt-5.6-sol` no settings.json recebia: `[400]: Claude Code is not supported on this endpoint. Please use the dedicated Anthropic-format endpoint at https://cc.freemodel.dev`.

## Causa raiz
O provider `freemodel-dev` do OmniRoute está definido no bundle compilado (`omniroute/open-sse/config/providers/registry/freemodel-dev/index.ts`) com `format:"openai"` + `baseUrl:"https://api.freemodel.dev/v1/chat/completions"`. Esse endpoint (OpenAI format) **rejeita Claude Code**. O freemodel tem um endpoint **Anthropic-format dedicado** em `https://cc.freemodel.dev`, que é o que o site oficial recomenda (`ANTHROPIC_BASE_URL: https://cc.freemodel.dev`).

## Solução aplicada (paralela, sem tocar no OmniRoute)
1. **Chave API descriptografada** do DB do OmniRoute (AES-256-GCM, static salt `omniroute-field-encryption-v1`, scrypt N=2^14 r=8 p=1): `fe_oa_aa1eb37f2e3d6622152f4ab0953df6e3e524886f4c8b68c1`
2. **`~/.claude/settings-freemodel.json`** — perfil com `ANTHROPIC_BASE_URL=https://cc.freemodel.dev`, `ANTHROPIC_MODEL=claude-fable-5`, OPUS/SONNET/HAIKU/SMALL_FAST mapeados.
3. **`~/.claude/claude-freemodel.cmd`** e **`.sh`** — scripts de launch que setam env vars + `claude --settings`.
4. Atalho `~/claude-freemodel.cmd` criado.

## Endpoint cc.freemodel.dev — catálogo (8 modelos, todos Anthropic-format)
`claude-opus-5`, `claude-opus-4-8`, `claude-opus-4-7`, `claude-fable-5`, `claude-sonnet-4-6`, `claude-sonnet-5`, `claude-opus-4-6`, `claude-haiku-4-5-20251001`

## Testes realizados
- `claude-fable-5` via `cc.freemodel.dev/v1/messages` → **HTTP 200**, responde com thinking + texto.
- Streaming SSE → HTTP 200 (pings + resposta). Suporta Claude Code.
- Latência: 33-95s (lentidão quando há limite de concorrência do plano gratuito).

## Como usar
- OmniRoute (padrão): `claude` — mantém settings.json atual
- Freemodel Fable 5: `claude-freemodel` (ou `bash ~/.claude/claude-freemodel.sh`)
- Para alternar manualmente: `claude --settings ~/.claude/settings-freemodel.json`

## Correção alternativa (opcional, futura)
Se quiser que o OmniRoute sirva o freemodel, editar `omniroute/open-sse/config/providers/registry/freemodel-dev/index.ts`: `format:"openai"` → `"claude"`, `baseUrl` → `"https://cc.freemodel.dev"`, e rebuild do bundle. Mas o perfil paralelo é mais robusto (não se perde em update). Ver [[omniroute-provedores-2026-07-25]].
