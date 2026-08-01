---
name: procedimento-desbloquear-modelos
description: "Manual reutilizável para adicionar/desbloquear qualquer modelo ou provider no Claude Code + OmniRoute — diagnóstico, descriptografia, endpoints, perfil paralelo"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 429df28a-a731-4046-ae7a-4bb9707a5cb6
  modified: 2026-07-31T02:23:25.718Z
---

# Procedimento — Desbloquear novos modelos/providers (Claude Code + OmniRoute)

> Validado em 31/Jul/2026 com freemodel.dev (Fable 5). Aplicável a qualquer provider novo
> (freemodel, openrouter, nvidia, oc/*, zmf/*, claude-code-compatible, anthropic-compatible, etc.)

## Arquitetura do ambiente
- **Claude Code** lê `~/.claude/settings.json` (env vars) → aponta para `ANTHROPIC_BASE_URL`.
- **OmniRoute** (`omniroute@3.8.48`, daemon, porta **20128**) é o proxy padrão. DB em `~/.omniroute/storage.sqlite`.
- Providers do OmniRoute definidos em `D:\SPECT\tools\npm-global\node_modules\omniroute\open-sse\config\providers\registry\<provider-id>\index.ts` (fonte) + bundle compilado em `dist\.build\next\server\chunks\open-sse_142psi3._.js`.
- Modelos expostos ao Claude Code: `providers list` → `/v1/models` → prefixo `provider/model` (ex.: `fmd/gpt-5.6-sol`, `nvidia/z-ai/glm-5.2`, `oc/deepseek-v4-flash-free`).

## PASSO 1 — Diagnóstico (quando um modelo não funciona)
Testar o modelo via proxy OmniRoute (formato Anthropic, é o que o Claude Code usa):
```bash
curl -s 'http://localhost:20128/v1/messages' \
  -H "x-api-key: $ANTHROPIC_AUTH_TOKEN" \
  -H "content-type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -d '{"model":"<provider>/<modelo>","max_tokens":30,"messages":[{"role":"user","content":"oi"}]}'
```
Listar modelos disponíveis: `curl -s http://localhost:20128/v1/models -H "x-api-key:$ANTHROPIC_AUTH_TOKEN"`
Ver providers: `omniroute providers list` · Testar: `omniroute providers test <id>`
Ver logs de chamadas (crucial para erros): `~/.omniroute/call_logs/YYYY-MM-DD/*.json` — contêm `summary.requestedModel`, `summary.targetFormat`, `error`, `requestBody`.

## PASSO 2 — Interpretar erros típicos
| Erro | Significado | Ação |
|---|---|---|
| `400 Claude Code is not supported on this endpoint. Please use the dedicated Anthropic-format endpoint at <url>` | Provider aponta p/ endpoint OpenAI, mas exige endpoint Anthropic dedicado p/ Claude Code | Usar o endpoint Anthropic-format do provider (geralmente `/v1/messages`), ex.: freemodel → `https://cc.freemodel.dev` |
| `403 insufficient_quota` | Cota grátis esgotada (oc/*-free) | Trocar de provider |
| `404 No active credentials` / `401` | Credencial ausente/errada no OmniRoute (zmf/zenmux) | Cadastrar/revalidar chave no dashboard |
| `429 rate_limit` / `Concurrency limit exceeded` | Limite de concorrência do plano grátis | Aguardar; evitar testes em paralelo |
| `500 Failed to start container` | Backend sobrecarregado | Tentar de novo mais tarde |
| `502 Auggie CLI exited` | Provider quebrado (aug/*) | Não usar |

## PASSO 3 — Endpoint Anthropic-format (a correção mais comum)
Se o provider rejeita Claude Code, procurar o endpoint Anthropic-format dedicado:
- freemodel.dev: `https://cc.freemodel.dev` (catálogo: claude-opus-5, claude-fable-5, claude-sonnet-5, etc.)
- z.ai: `https://api.z.ai/api/anthropic/v1/messages`
- minimax: `https://api.minimax.io/anthropic/v1/messages`
- kimi: `https://api.kimi.com/coding/v1/messages`
Testar o catálogo: `GET https://<endpoint>/v1/models` (sem auth retorna lista).

## PASSO 4 — Obter a chave API (descriptografar do OmniRoute)
As chaves ficam encriptadas (AES-256-GCM) em `provider_connections.api_key`. Formato: `enc:v1:<iv_hex>:<ct_hex>:<tag_hex>`. Derivação: `scryptSync(secret, "omniroute-field-encryption-v1", 32)` com `secret = STORAGE_ENCRYPTION_KEY` (em `~/.omniroute/.env`).
> Uso: é a chave do próprio usuário, para configurar o próprio ambiente — ok descriptografar.

Node (replicação exata — Python falha no scrypt):
```js
import sqlite3 from "node:sqlite";
import { createDecipheriv, scryptSync } from "node:crypto";
const db = new sqlite3.DatabaseSync("storage.sqlite");
const row = db.prepare("SELECT api_key FROM provider_connections WHERE provider='<provider>'").get();
const secret = "<STORAGE_ENCRYPTION_KEY>";
const k = scryptSync(secret, "omniroute-field-encryption-v1", 32);
const [_, , iv, ct, tag] = row.api_key.split(":");
const d = createDecipheriv("aes-256-gcm", k, Buffer.from(iv,"hex"));
d.setAuthTag(Buffer.from(tag,"hex"));
console.log(Buffer.concat([d.update(Buffer.from(ct,"hex")), d.final()]).toString());
```
Fallback legacy: salt dinâmico = `sha256(secret).slice(0,16)`.

## PASSO 5 — Testar o endpoint direto (com a chave descriptografada)
```bash
curl -s 'https://<endpoint>/v1/messages' \
  -H "x-api-key: <chave>" -H "content-type: application/json" \
  -H "anthropic-version: 2023-06-01" \
  -d '{"model":"<modelo>","max_tokens":50,"messages":[{"role":"user","content":"oi"}]}'
```
- HTTP 200 + texto → ok. Testar **streaming** (`"stream":true`) — essencial p/ Claude Code.
- Latência alta (30-95s) = normal em planos grátis (limite de concorrência).

## PASSO 6 — Criar perfil paralelo (NÃO mexer no settings.json padrão)
Criar 3 arquivos (base: `C:\Users\spect\.claude\`):
1. **`settings-<provider>.json`** — perfil dedicado:
```json
{
  "env": {
    "ANTHROPIC_API_KEY": "<chave>",
    "ANTHROPIC_AUTH_TOKEN": "<chave>",
    "ANTHROPIC_BASE_URL": "https://<endpoint-anthropic>",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1",
    "ANTHROPIC_MODEL": "<modelo-principal>",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "<modelo>",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "<modelo2>",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "<modelo3>",
    "ANTHROPIC_SMALL_FAST_MODEL": "<modelo3>"
  },
  "model": "opus",
  "effortLevel": "high",
  "theme": "dark",
  "switchModelsOnFlag": false
}
```
2. **`claude-<provider>.cmd`** + **`.sh`** — scripts de launch que setam as env vars e chamam `claude --settings "...\settings-<provider>.json"`.

Uso: `claude` = padrão (OmniRoute); `claude-<provider>` = provider novo. Os dois coexistem.

## PASSO 7 — (Opcional) Corrigir o provider DENTRO do OmniRoute
Para o OmniRoute servir o provider, editar `omniroute/open-sse/config/providers/registry/<provider>/index.ts`:
- `format: "openai"` → `"claude"` quando o endpoint exige Anthropic
- `baseUrl` → endpoint Anthropic-format
- **Cuidado**: mudanças se perdem em update do pacote. O perfil paralelo (PASSO 6) é mais robusto.

## Regras absolutas
1. **Nunca** testar em paralelo 3+ chamadas ao mesmo plano grátis — dispara `Concurrency limit exceeded` e confunde diagnóstico.
2. Variáveis de ambiente só relidas no início da sessão — **reiniciar Claude Code** após editar settings.
3. Se o provider exige Anthropic-format e o OmniRoute aponta OpenAI, o erro "Claude Code is not supported" aparece **intermitente** (backend às vezes aceita, às vezes não) — não é flakiness aleatório, é endpoint errado.
4. Verificar `~/.omniroute/call_logs/` antes de assumir que um provider está morto — o log mostra o `targetFormat` e o `error` exatos.
5. Latência alta no 1º token = normal p/ planos grátis; não trocar de modelo por causa disso.

## Referências
- Providers OmniRoute funcionando/mortos: [[omniroute-provedores-2026-07-25]]
- Caso de uso real: [[freemodel-fable5-paralelo]]
