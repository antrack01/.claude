---
name: sessao-25jul2026-resume
description: "Ponto de retomada 25/Jul — NTDataExporter completo, /api/compare funcional, strikes filtrados ±2%, pendências put_dex e zcvr"
metadata: 
  node_type: memory
  type: session_resume
  date: 2026-07-25
  originSessionId: f3311d2e-1e63-497b-9a60-b0afb6dfcfcc
  modified: 2026-07-25T03:18:06.263Z
---

# Ponto de Retomada — 25/Jul/2026

## Estado Atual
- ✅ NTDataExporter lê por reflexão: RTI + Originais (ambos os charts)
- ✅ /api/compare no server.js — comparação lado a lado
- ✅ Strikes filtrados ±2% do spot (igual original)
- ✅ ChartLabel multi-chart (rti + orig)

## Pendências para Próxima Sessão
1. **agg_put_dex 3× superestimado** — investigar put_delta
2. **zcvr/ocvr com sinal invertido** — vanna calculation bug
3. Validação com mercado ao vivo (segunda-feira)
4. Fase 2: migrar Strategy → AddOn + MCP nativo

## Sessões Relacionadas
- [[sessao-24jul2026-ntdataexporter]]
- [[startup-guide]]
