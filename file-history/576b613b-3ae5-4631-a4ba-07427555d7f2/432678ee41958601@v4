---
name: cboe-server-reconstrucao
description: Reconstrução do cboe_server_v2 - replanejar do zero em 17/Jul/2026
metadata:
  type: project
---

## Projeto: cboe_server_v2 — Reconstrução do Núcleo de Cálculos

**Data da sessão:** 17/Jul/2026
**Diretório do projeto:** `D:\SPECT\RTI-Local\novo-servidor\`
**Status:** IMPLEMENTAÇÃO CONCLUÍDA (2406 linhas) + validador estrutural. Aguardando teste em pregão (segunda-feira).

### Decisões da sessão
1. **REAPROVEITAR** infraestrutura existente (HTTP server, OpenBB/CBOE, CSV writer)
2. **REESCREVER** núcleo de cálculos do zero — sem ler patches antigos nem código anterior de cálculos (evitar viés)
3. **NÃO** modificar o cboe_server_v2.py em produção durante a reescrita

### Causa raiz estrutural do problema
API real usa WebSocket + Protobuf + Zstandard com atualizações a cada ~5s. CBOE via OpenBB oferece snapshots a cada 60s+. FlowCalculator foi projetado para streaming em tempo real, não para snapshots espaçados.

### O que foi analisado nesta sessão
- SPEC (4).md — contrato completo dos campos de saída
- DESIGN.md — arquitetura em 6+1 camadas
- gexbot.spec3.yaml — spec oficial da API GexBot
- JSONs capturados (poll + data) — formato real da API
- Request_Response_timming RT.txt — timing de requests
- cboe_server_v2_LIVE_20260715.py — servidor atual (2385 linhas)

### Descobertas críticas da análise

1. **Sinal DEX invertido**: API real mostra `agg_call_dex` NEGATIVO e `agg_put_dex` POSITIVO — inverso do servidor atual
2. **net_dex ≠ agg_dex**: API tem `net_call_dex`/`net_put_dex` separados de `agg_call_dex`/`agg_put_dex`
3. **chain_strikes e greeks_strikes**: não existem no servidor atual — precisam ser criados
4. **Escala sint32**: campos de flow/greeks na API são `sint32` sem multiplicador monetário
5. **`one_` fields**: period="full" vs period="zero" para classic_majors/state_majors/chain_strikes
6. **greeks_strikes** só tem period="zero" (gregos não fazem sentido para full/all-DTE)

### Documentos de referência
- `D:\SPECT\RTI-Local\Projeto new server\SPEC (4).md` — contrato de saída
- `D:\SPECT\RTI-Local\Projeto new server\DESIGN.md` — arquitetura em camadas
- `D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\` — JSONs capturados da API real
- `D:\SPECT\GBX-ORIGIN-V3\gexbot.spec3.yaml` — spec oficial da API
- `D:\SPECT\RTI-Local\novo-servidor\PLANO.md` — plano de implementação
- `D:\SPECT\RTI-Local\novo-servidor\STATUS.md` — status do projeto

### Regras da implementação
- Não ler código antigo de cálculos durante a implementação (evitar viés das 3 tentativas anteriores)
- Validar cada campo contra os JSONs capturados da API real
- Usar exclusivamente os dados da CBOE via OpenBB como fonte
- NQ_NDX usa chain QQQ como proxy (nunca chain NDX CBOE)

**Why:** 3 meses de tentativas de corrigir o servidor existente falharam porque o núcleo de cálculos foi ajustado empiricamente sem reescrever a base. A abordagem correta é reescrever do zero mantendo apenas a infraestrutura periférica.
