---
name: entry-swap-fix-23jul
description: "Correção entry[1]/entry[2] swap no strikes_json — alinhamento com formato real da API GexBot"
metadata: 
  node_type: memory
  type: reference
  date: 2026-07-23
  originSessionId: 3b1c1b71-2716-415a-a7cf-e81bae711d85
  modified: 2026-07-23T15:12:43.758Z
---

# Correção entry[1]/entry[2] — Chain Strikes Format

## O Problema
Documentação e código tinham entry[1]=net_gex_oi, entry[2]=net_gex_vol. Análise de captures da API real (22/Jul) mostrou que é o inverso: entry[1]=net_gex_vol, entry[2]=net_gex_oi.

## O que mudou
- **build_chain_strikes()**: swap na ordem do array + lambdas s[1]↔s[2]
- **_scale_chain_strikes_nq()**: nomes de variáveis e append corrigidos
- **build_chain_levels()**: `s[1]` agora lê net_gex_vol (antes net_gex_oi) — leve mudança comportamental
- **validar_numerico.py**: validação corrigida para novo formato
- **test_parse.py**: dados de teste corrigidos
- **api-gexbot-referencia.md**: documentação atualizada

## Impacto verificado
- ✅ NT ladder: NÃO afetado (usa inner[0], não entry[1]/entry[2])
- ✅ major_pos_vol/major_neg_vol: continuam corretos (lambdas atualizadas)
- ✅ major_pos_oi/major_neg_oi: continuam corretos (lambdas atualizadas)
- ✅ sum_gex_vol/sum_gex_oi: continuam corretos (lambdas atualizadas)
- ⚠️ build_chain_levels: agora usa net_gex_vol em vez de net_gex_oi (mudança menor, ainda razoável)
- ✅ Greeks_strikes: NÃO afetado (formato diferente)
- ✅ NQ scaling: NÃO afetado (comentários e variáveis atualizados)

## OI_RATIO — Não implementado
A diferença de ~37.000× no sum_gex_oi (nosso vs API) é real mas não calibrada linearmente. Razio muda entre QQQ e NQ. NT não usa sum_gex_oi para renderização. Decidido não aplicar fator cego sem entender o filtro de strikes da API.

**Why:** Aplicar OI_RATIO mascararia o problema real (fonte de dados errada — CME vs CBOE) sem benefício para o NT ladder. 
**How to apply:** Se no futuro for necessário alinhar sum_gex_oi com a API, calibrar via regressão contra captures, não com fator fixo.

### Status 23/Jul — CONFIRMADO DEFINITIVO
- ✅ Entry swap: entry[1]=net_gex_vol, entry[2]=net_gex_oi **NÃO REVERTER**
- ✅ NT ladder: **NÃO afetado** pelo swap (usa inner[0])
- ✅ Validação contra captures da API (22/Jul): match perfeito do formato
- Ver [[sessao-23jul2026-resume]] para estado completo
