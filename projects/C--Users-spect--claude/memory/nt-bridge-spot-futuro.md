---
name: nt-bridge-spot-futuro
description: "NTDataExporter: leitura por reflexão de indicadores NT8, comparação RTI vs Originais, evolução para AddOn+MCP"
metadata: 
  node_type: memory
  type: project
  date: 2026-07-24
  modified: 2026-07-25T02:45:12.990Z
  originSessionId: f3311d2e-1e63-497b-9a60-b0afb6dfcfcc
---

# NT Bridge — NTDataExporter Patch (24/Jul v3.2)

## Status Atual (24/Jul)
O `NTDataExporter.cs` foi expandido de um simples exportador de OHLCV para um **leitor por reflexão de indicadores NT8**. Elimina a dependência de CSV e fornece dados em tempo real da memória dos indicadores.

## O Que Faz Agora
- Lê 2× `RetailTraderPointV3_Local` (NQ_NDX + QQQ) via reflexão
- Lê 1× `RT_OptionsSentiment_Local` via reflexão
- Lê originais `RetailTraderPointV3` e `RetailTraderOptionsVolumeV3` (outro chart)
- Suporta múltiplos charts via `ChartLabel` → arquivos separados
- Server.js com endpoint `/api/compare` (RTI vs Original lado a lado)
- Screenshot stub (planejado para fase 2 com AddOn)

## Arquivos
- `D:\SPECT\tools\nt-data-exporter\NTDataExporter.cs` — Strategy NT8 (~580 linhas)
- `D:\SPECT\tools\nt-data-exporter\server.js` — Node HTTP server (porta 7890)
- Saída: `D:\SPECT\nt-data\chart_data_{ChartLabel}.json`

## Para Usar
1. Compilar no NinjaScript Editor (NT8)
2. Adicionar ao chart com os indicadores
3. Configurar `ChartLabel` (ex: "rti" ou "orig")
4. Rodar server.js
5. Endpoint de comparação: `GET /api/compare`

## Próximo Passo (Fase 2)
- Converter Strategy → AddOn (modelo hoquet98/ninjatrader-mcp)
- Adicionar MCP nativo (stdio) — nt_* viram tools do Claude Code
- Screenshot via GetScreenshot (occlusion-proof, com Dispatcher.Invoke)
- Leitura via reflexão dos indicadores no AddOn (já validado na Strategy)

## Sessões Relacionadas
- [[sessao-24jul2026-ntdataexporter]] — Documentação completa do patch
- [[startup-guide]] — Passo 4 atualizado
