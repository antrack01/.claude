---
name: sessao-31jul2026-varredura-correcoes
description: Sessão 31/Jul — varredura exaustiva (5 agentes) das correções para novo cboe_server_v?.py — relatório minucioso em D:\SPECT\segundo-cerebro\memory\sessions\sessao-31jul2026-varredura-correcoes.md
metadata: 
  node_type: memory
  type: project
  date: 2026-07-31
  originSessionId: c7d4b6f3-2730-4d4b-95dd-76c0fcda295a
  modified: 2026-07-31T15:11:47.078Z
---

# Sessão 31/Jul/2026 — Varredura completa para novo cboe_server_v?.py

Relatório completo: `D:\SPECT\segundo-cerebro\memory\sessions\sessao-31jul2026-varredura-correcoes.md`

## O que foi feito
Varredura exaustiva (5 agentes Explore em paralelo) sobre GBX-ORIGIN-V3, novo-servidor, barchart_integration, ATUALIZAÇÕES, Opus 5, e memórias. Consolidado tudo que deve ser revisado/implementado/atualizado para o novo `cboe_server_v?.py`.

## Achados-chave
- **3 CORRIGIDO*.py NÃO são duplicados** (MD5 distintos; cadeia incremental base→+ratio diário→+fórmula spot²/Barchart arquivado).
- **Kernel autoritativo (conventions.py, Fase 1 fechada):** GEX_SPOT_EXPONENT=2 [CALIBRADO], CONTRACT_MULT_AGGREGATE=1.0, EXPOSURE_NORMALISER indeterminado (sentinela falha), STATE_FACTOR=0.25 refutado, basis ADITIVO, val1/val2=IV, DEFAULT_LIQUIDITY combine="or", sinal _DEALER_SIGN (R3 vanna call=+1/put=−1; R5 charm 2T; R6 S² refutado).
- **10 contradições entre documentos** (zero_gamma cumsum vs per-strike, R5/R6/R3 vs Opus 5, VEX Δσ vs −IV, perspectiva agg dealer vs cliente, NetValue [−200,200], zgr/o_* janela) — novo servidor precisa decidir explicitamente.
- **Fator 41,16:** zero_gamma NQ = zero_gamma QQQ × 41,16 (104/104 linhas) — computed_in obrigatório.
- **Dois zero_gamma diferentes:** API correto (≤1,3% spot) vs calc_structural_levels cumsum quebrado (outliers −11 a −70%, 8469.89). Decisão: API autoritativo + recomputed, NUNCA clamp→spot.
- **state_* fabricadas em 3 camadas** (artefato auto-confirmante) — remover das 3 simultaneamente.
- **Array opaco RESOLVIDO:** histórico defasado em grade ~300 s (b[k+1](t)=b[k](t−300s)); conventions.py ainda diz "DESCONHECIDA" — atualizar.
- **BASIS_MAX_AGE_S:** conventions.py tem 900 [ARBITRÁRIO]; sessão decidiu 300 [CALIBRADO] (período medido ~900s) — defasagem a corrigir.
- **V3 bugs ativos:** zero_gamma cumsum, outlier 8469.89, state_* 3 camadas, delta_pos/neg_vol=0, regressão B2-C (gamma_is_bs gravado mas nunca lido), _flow_scales zgr 0.9, sem require_supported_ticker.

## Próximos passos
1. Decidir as 10 contradições da Parte 5 do relatório (agora delegado ao prompt Fable 5).
2. Atualizar conventions.py (BASIS 300, OPAQUE [CALIBRADO], docs expoente).
3. Gerar novo cboe_server_v?.py (base v3 + correções 0–7 do CHANGELOG) — via Fable 5.
4. Revalidar contra captures reais.
5. Rodar o prompt Fable 5 (abaixo).

## 🆕 Prompt Fable 5 GERADO (31/Jul) — Tarefa B/C do dia
- **Arquivo:** `D:\SPECT\GBX-ORIGIN-V3\Análises projeto cboe\prompt-fable5-revisao-varredura.md`
- **Como usar:** colar no perfil `claude-freemodel` (Fable 5, cc.freemodel.dev). Anexar/indicar os 13 itens da Seção 4 (referências obrigatórias), começando pelo relatório de varredura.
- **Escopo do prompt:** (1) REVISÃO + resolução das 10 contradições da Parte 5; (2) CORRIGIR/RECRIAR sem viés o cboe_server_v?.py (contrato Parte 7); (3) FINALIZAR Gammetric híbrido NT8 (responder 3 perguntas Opus 5, schema JSON, 5 componentes, plano fases 2–4).
- **Regras duras embutidas:** nunca clamp→spot, nunca 0.0 default, nunca nomear array opaco, nunca reverter R3/R5, sem EMA, sentinela falha ruidosa, test_no_magic_signs, proveniência [CALIBRADO]/[DERIVADO].

Ver [[startup-guide]], [[sessao-30jul2026-opus-indicador]], [[api-gexbot-referencia]], [[entry-swap-fix-23jul]].
