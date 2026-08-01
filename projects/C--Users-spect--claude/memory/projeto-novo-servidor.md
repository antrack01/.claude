---
name: projeto-novo-servidor
description: Projeto cboe_server_v2 — substituto local para API GexBot
metadata: 
  node_type: memory
  type: project
  originSessionId: a25a956c-c20a-483e-b105-9ec085b1c952
  modified: 2026-07-20T23:35:31.412Z
---

# Projeto: cboe_server_v2 (novo-servidor)

**Diretório:** `D:\SPECT\RTI-Local\novo-servidor\`
**Arquivo principal:** `cboe_server_v2.py` (2406 linhas)

## Status (20/Jul/2026 — final)
- Servidor HTTP rodando em `127.0.0.1:8081`
- Fases 0-8 implementadas, bugs críticos corrigidos (calc_dex_levels, FlowCalculator)
- CSV NQ_NDX.csv com 52 campos, chain_strikes/greeks_strikes com formato corrigido
- Interpolação NQ step $8.0 (144 strikes), zero_gamma por interpolação direta do net_gex
- Estabilização do zgr forçando sinal = gamma_exp

## NOVAS DESCOBERTAS (20/Jul — análise GexBot site + antrack01 fork)

### Fonte oficial: Site GexBot (gexbot.com/apidocs)
Documentação completa da API REST extraída manualmente (SPA não indexável por scrape):
- 17 endpoints documentados (tickers, classic/*, state/*, orderflow, hist, eod, websocket, research)
- Nosso servidor implementa ~3 (orderflow, chain_strikes ≈ classic, greeks_strikes ≈ state)
- Faltam: /majors, /maxchange, tickers, historico, websocket, futures/conversion, research

### Fórmulas confirmadas pelo código do fork antrack01/gamma-vanna-charm (MIT)
- **GEX** = Gamma × OI × 100 × S² × 0.01 (spot ao quadrado!)
- **VEX** = Vanna × OI × 100 × S × IvMove
- **CEX** = Charm × OI × 100 × S / 365
- **Gamma BS** = q_disc × φ(d₁) / (S × σ × √T) — igual ao nosso
- **Vanna BS** = -q_disc × φ(d₁) × d₂ / σ — igual ao nosso
- **Charm BS** = q·q_disc·Φ(±d₁) - termo_comum (precisamos verificar o nosso)

### Convenção de sinais do fork (DefaultNaiveExposureSignModel)
- Assumption: dealers long calls, short puts (DDOI)
- Call → exposição positiva (+|x| para gamma, +x para vanna/charm)
- Put → exposição negativa (-|x| para gamma, -x para vanna/charm)

### Modelo Flow-Implied Dealer (código aberto no fork)
Pipeline de classificação de orderflow:
1. Baseline: Calls = +OI, Puts = -OI
2. A cada snapshot: classifica lado do cliente via quote (bid/ask/mid)
3. Ajusta confiança por IV delta e OI delta
4. dealerContractsDelta = -customerSide × volumeDelta × confidence
5. dealerContracts alimentam GEX/VEX/CEX (mesmas fórmulas)

### Diferenças críticas entre GexBot oficial e fork

| Componente | Fork antrack01 | GexBot (site oficial) |
|---|---|---|
| Vanna | V × OI × 100 × S × IvMove (default configurável) | Σ(vanna × OI × IV × -1) (colapso IV a zero) |
| zero_gamma | Não calculado | "spline interpolation on gex by volume" |
| net_dex/agg_dex | Não calculado | Orderflow classification engine |
| gexoflow/dexoflow | Não calculado | Não é derivada temporal (imbalance-based) |

### Diagnóstico: Por que valores não batem
1. GEX: falta multiplicar por S (usamos S em vez de S²) — diferença de ~700× QQQ, ~29000× NQ
2. VEX: usamos 1% IV increase; GexBot usa colapso a zero (× IV × -1); fork usa IvMove configurável
3. net_dex: nós usamos volume/OI; API usa orderflow classification (net imbalance)
4. gexoflow: nós usamos zgr_t - zgr_{t-1}; API usa call_imbalance - put_imbalance (por transação)

## Próximas ações priorizadas
1. **Corrigir fórmula GEX** — adicionar S² (multiplicar por spot mais uma vez)
2. **Corrigir fórmula VEX** — decidir: colapso IV (GexBot) ou IvMove configurável (fork)
3. **Corrigir fórmula CEX** — verificar divisão por 365 (ou 8760)
4. **Implementar endpoints /majors** — classic e state
5. **Avaliar flow-implied dealer** — adaptar código do fork (MIT) para nossa pipeline
6. **Validar contra capturas com fórmulas corrigidas**

## Arquivos de referência
- `PLANO.md`, `STATUS.md`, `validador_estrutural.py`
- SPEC: `D:\SPECT\RTI-Local\Projeto new server\SPEC (4).md`
- Capturas API: `D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\`
- Indicador NT Gamma: `C:\Users\spect\Documents\NinjaTrader 8\bin\Custom\Indicators\RT_GammaLevels_Local.cs`
- Indicador NT Sentiment: `C:\Users\spect\Documents\NinjaTrader 8\bin\Custom\Indicators\RT_OptionsSentiment_Local.cs`
- Fork referência: `https://github.com/antrack01/gamma-vanna-charm` (fork de devvranger)
- Site GexBot: `https://gexbot.com/apidocs` (documentação oficial)

## Lições aprendidas
- SPA com JS não é indexável por scrape — necessário navegação manual
- Site do criador é a fonte definitiva, não suposições ou inferências
- Código aberto do antrack01 confirmou fórmulas BS, convenção de sinais e modelo flow-implied
- GexBot tem fórmulas proprietárias (vanna colapso IV, net_dex por classification) que diferem do padrão
