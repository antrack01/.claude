---
name: barchart-integracao-23jul
description: "Sessão tarde 23/Jul — Implementação integração Barchart CME NQ no cboe_server_v2. Playwright, keep-alive, diferenças vs API GexBot"
metadata: 
  node_type: memory
  type: project
  date: 2026-07-23
  originSessionId: 3d4f2442-dcfb-4b01-a7ae-0a30303e22cb
  modified: 2026-07-23T20:16:52.509Z
---

# Integração Barchart — 23/Jul/2026 (tarde)

## O que foi feito
- Criado `barchart_client.py` com Playwright (login, fetch multi-expiration, prepare)
- Modificado `cboe_server_v2.py` para integrar Barchart como fonte NQ real (flag `--use-barchart`)
- Keep-alive browser headless durante NY session (10:30-17:00 BRT)
- 4 expirações trimestrais por ciclo (57-330 DTE, ~1400 records)

## Resultados vs API GexBot
- net_gex_vol: Barchart=-25, API=-2.600, QQQ=-558.806 (melhorou 27.000× mas ainda 100× menor)
- zgr: Barchart=-781, API=-3.731, QQQ=-23 (melhorou 35× mas ainda 4.8× menor)
- zero_gamma: Barchart=29.350, API=28.607, QQQ=28.654 (pior que QQQ)
- chain_strikes: Barchart step $500, API step $8 (muito esparso)

## Problemas identificados
1. Barchart retorna dados fixos (mesmo OI p/ qualquer expiração)
2. Playwright EPIPE ao finalizar processo (causa quedas)
3. Apenas 12/494 registros são Barchart (restante QQQ fallback)
4. OI parcial: apenas 65% dos strikes têm OI

## Arquivos
- `D:\SPECT\RTI-Local\novo-servidor\barchart_integration\barchart_client.py`
- `D:\SPECT\RTI-Local\novo-servidor\barchart_integration\cboe_server_v2_barchart.py`
- `.env` com credenciais

**Próximo passo:** Estabilizar Barchart, limpar CSV para escala correta, entender diferença de magnitude.
