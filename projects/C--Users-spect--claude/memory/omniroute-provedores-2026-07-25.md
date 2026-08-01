---
name: omniroute-provedores-2026-07-25
description: "Estado dos provedores do OmniRoute (porta 20128) em 25/Jul/2026 — quais funcionam, quais morreram, config Claude Code (Proposta A)"
metadata: 
  node_type: memory
  type: reference
  originSessionId: bc1e7b46-d31a-45ff-ad6b-7e92cb183478
  modified: 2026-07-26T00:35:57.030Z
---

OmniRoute (v3.8.48, `omniroute@3.8.48`) é o **provider do Claude Code** nesta máquina — proxy OpenAI/Anthropic-compatible em `http://localhost:20128` (PID variável, daemon). Auth via `ANTHROPIC_AUTH_TOKEN` + `ANTHROPIC_BASE_URL` no `~/.claude/settings.json` env. DB em `~/.omniroute/storage.sqlite`. OAuth status do CLI dá 401 (cosmético).

## Provedores TESTADOS em 25/Jul/2026 (~20:30)

### ✅ Funcionando (pilares estáveis)
- **`nvidia/*` (NVIDIA NIM API)** — grátis, estável, sem billing. **Pilar principal.**
  - `nvidia/z-ai/glm-5.2` — 6–16s, código correto. Bom p/ Sonnet.
  - `nvidia/deepseek-ai/deepseek-v4-flash` — 6–8s, forte em código. Bom p/ Opus.
  - `nvidia/openai/gpt-oss-20b` — **4.5s, o mais rápido testado**, código correto. Bom p/ Haiku/SmallFast.
  - `nvidia/nvidia/llama-3.3-nemotron-super-49b-v1.5` — responde (6s) mas devolve vazio em prompt de código (POOR p/ tool-call).
  - `nvidia/qwen/qwen3-next-80b-a3b-instruct` — funciona mas ~39s (lento).
- **`auto/*`** — roteadores internos, degradam graciosamente se backend cai. Úteis como fallback/resiliência.
  - `auto/best-coding`, `auto/best-free`, `auto/best-reasoning`, `auto/best-coding-fast`, `auto/cheap`, `auto/smart`, `auto/chat`, `auto/fast` — todos funcionaram (5–16s).

### ❌ Mortos/quebrados (NÃO usar)
- **`oc/*-free` (OpenCode free)** — `403 insufficient_quota`. **Cota grátis esgotada.** Incluía `oc/deepseek-v4-flash-free`, `oc/minimax-m3-free`, `oc/qwen3.6-plus-free`, `oc/ling-2.6-1t-free`, `oc/nemotron-3-super-free`, `oc/big-pickle`, `oc/trinity-large-preview-free`, `oc/minimax-m2.5-free`.
- **`zmf/*` e `zenmux-free/*`** — `404 No active credentials` (sem credencial configurada no OmniRoute). GLM 4.7 flash free, Ling 1T, DS Reasoner, etc.
- **`ddgw/*` (DuckDuckGo)** — `429 rate_limit` / `418 anti-abuse challenge`. Não serve p/ uso agentic.
- **`aug/*` (Auggie CLI / Augment)** — `502 Auggie CLI exited code 1`. Quebrado. Claude/Gemini/GPT/Kimi/Prism.
- **`veo-free`, `veoaifree-web`, `pepper`, `mimocode`, `zw`, `zai-web`** — vídeo/derivados ou sem credencial; não testar p/ chat.
- **NIM mortos (404/timeout/429)**: `nvidia/moonshotai/kimi-k2.6` (404 — removido), `nvidia/deepseek-ai/deepseek-v4-pro` (timeout), `nvidia/minimaxai/minimax-m2.7` (timeout), `nvidia/openai/gpt-oss-120b` (timeout), `nvidia/qwen/qwen3.5-397b-a17b` (429 cooldown), `nvidia/meta/llama-3.3-70b-instruct` (timeout), `nvidia/mistralai/mistral-large-2-instruct` (404).

⚠️ **Kimi K3 não existe aqui** — só `kimi-k2.6` e está 404 no NIM. Não acreditar em hype de "Kimi K3 free". Ver [[sessao-25jul2026-calibracao]] para contexto do projeto principal.

## Config atual do Claude Code (Proposta A — aplicada 25/Jul/2026 21:32)

`~/.claude/settings.json` env (backup em `settings.json.bak.20260725_213226`):
```
ANTHROPIC_BASE_URL              http://localhost:20128
ANTHROPIC_DEFAULT_OPUS_MODEL    nvidia/deepseek-ai/deepseek-v4-flash   (era oc/deepseek-v4-flash-free ❌)
ANTHROPIC_DEFAULT_SONNET_MODEL  nvidia/z-ai/glm-5.2                    (mantido ✅)
ANTHROPIC_DEFAULT_HAIKU_MODEL   nvidia/openai/gpt-oss-20b              (era nvidia/minimaxai/minimax-m2.7 ❌)
ANTHROPIC_MODEL                 nvidia/deepseek-ai/deepseek-v4-flash   (era oc/deepseek-v4-flash-free ❌)
ANTHROPIC_SMALL_FAST_MODEL      nvidia/openai/gpt-oss-20b              (era Combo P1 — 45s muito lento)
```
Outras keys settings: `model: sonnet`, `effortLevel: high`, `theme: dark`, `switchModelsOnFlag: false`, statusLine via node.

**Lições:**
1. Variáveis de ambiente só relidas no início da sessão — **reiniciar Claude Code** após editar settings.json.
2. Antes de atribuir lentidão/falha a bugs do projeto, checar se slot model está apontando p/ provedor morto.
3. NIM é o pilar grátis; `oc/zmf/zenmux` são instáveis (cota/credencial); førmato do OmniRoute é **Anthropic Messages** (`/v1/messages`), não OpenAI chat completions ( dá JSONDecode)/403/404 falso).
4. `Combo P1` funciona mas é lento (45s) — inadequado p/ SmallFast.

**Como revalidar estado futuro:** `curl -s http://localhost:20128/v1/models -H "x-api-key:$ANTHROPIC_AUTH_TOKEN"` lista modelos; testar via `/v1/messages` (Anthropic format) com `python` em `D:\SPECT\tools\python`. Erros típicos: 403=quota esgotada, 404=no credentials/model removed, 429=cooldown rate, 502=auggie broken, timeout=backend sobrecarga.
