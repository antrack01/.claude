---
name: sessao-20jul2026-analise-gexbot
description: Sessão de 20/Jul/2026 — análise do site GexBot e fork antrack01/gamma-vanna-charm, descoberta de fórmulas proprietárias
metadata:
  type: project
  originSessionId: a25a956c-c20a-483e-b105-9ec085b1c952
  modified: 2026-07-20T23:35:49.161Z
---

# Sessão 20/Jul/2026 — Análise GexBot + antrack01 fork

## O que foi descoberto

### 1. Site GexBot (gexbot.com/apidocs)
- Documentação completa da API finalmente acessada (SPA com JS — não indexável por scrape)
- **17 endpoints REST** documentados: tickers, classic/*, state/*, orderflow, histórico, WebSocket, research, futures conversion
- **Nosso servidor implementa apenas ~3** endpoints dos 17
- Faltam: /majors (classic e state), /maxchange, tickers, hist, eod, websocket, futures/conversion, research

### 2. Fórmulas GexBot confirmadas no site oficial
- **GEX** = "zero_gamma = center of complex, spline interpolation on gex by volume"
- **VANNA** = colapso do IV a zero: `× IV × -1` (NÃO aumento de 1%)
- **net_dex** = "Total delta exposure from all positions (dex ladder)" — dex ladder usa orderflow classification
- **agg_dex** = "Cumulative delta from all transactions so far that day"
- **gexoflow** = "(call gex imbalance) - (put gex imbalance)" — NÃO é zgr_t - zgr_{t-1}
- **dexoflow** = "(bullish volume × dex) - (bearish volume × dex)"
- **Charm** = C × OI × 100 × S / (365 × 24) ($/hr)

### 3. Fork antrack01/gamma-vanna-charm (MIT, C#)
Código-fonte completo com fórmulas exatas:
- **GEX** = Γ × OI × 100 × S² × 0.01 (spot ao quadrado!)
- **VEX** = V × OI × 100 × S × IvMove
- **CEX** = C × OI × 100 × S / 365
- **Gamma BS** = q_disc × φ(d₁) / (S × σ × √T)
- **Vanna BS** = -q_disc × φ(d₁) × d₂ / σ
- **Charm BS** = q·q_disc·Φ(±d₁) - termo_comum
- **Sinal**: Call = +, Put = - (dealer long calls, short puts)

### 4. Modelo Flow-Implied Dealer (código aberto!)
Pipeline completa de classificação de orderflow:
1. Baseline: Calls = +OI, Puts = -OI
2. Classifica lado do cliente via quote (bid/ask/mid)
3. Ajusta confiança por IV delta e OI delta
4. dealerContractsDelta = -customerSide × volumeDelta × confidence
5. dealerContracts → GEX/VEX/CEX

### 5. Diagnóstico das discrepâncias
| Métrica | Nossa implementação | GexBot/antrack01 | Fator de erro |
|---|---|---|---|
| GEX | Γ × OI × 100 × S × 0.01 | Γ × OI × 100 × S² × 0.01 | Falta ×S (700-29000×) |
| VEX | 1% IV increase | Colapso IV a zero (× IV × -1) | Ordem de magnitude |
| net_dex | Volume-based | Orderflow classification engine | 4485× |
| gexoflow | zgr_t - zgr_{t-1} | call_gex_imb - put_gex_imb | Fórmula errada |

## Próximos passos
1. Corrigir GEX: S × S
2. Corrigir VEX: decidir colapso vs IvMove
3. Corrigir CEX: /365
4. Analisar capturas para ver quais endpoints são consumidos
5. Decidir se implementa flow-implied dealer do fork
6. Criar endpoints /majors faltantes

## Referências
- [[projeto-novo-servidor]]
- [[sessao-20jul2026-resumo]]
- D:\SPECT\RTI-Local\novo-servidor\cboe_server_v2.py
- https://gexbot.com/apidocs
- https://github.com/antrack01/gamma-vanna-charm
- https://github.com/devvranger/gamma-vanna-charm
