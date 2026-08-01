---
name: sessao-30jul2026-opus-indicador
description: Contexto completo lido 30/Jul/2026 da pasta Opus 5 — estado do cboe_server_next (Fase 1 fechada) + NOVO vetor addon NT8 híbrido aguardando confirmação Opus 5
metadata: 
  node_type: memory
  type: project
  originSessionId: 429df28a-a731-4046-ae7a-4bb9707a5cb6
  modified: 2026-07-30T18:02:03.189Z
---

# Sessão 30/Jul/2026 — leitura completa da pasta "Opus 5"

Origem dos docs: `D:\SPECT\GBX-ORIGIN-V3\Análises projeto cboe\Opus 5\` (+ 3 arquivos da pasta pai). Documento consolidado autoritativo: `cboe_server_next-referencia-consolidada-29jul.md` (já feito pra subir no GitLab e referenciar por blob URL no Duo Chat com Opus 4.8).

## Projeto: cboe_server_next (réplica fiel da API GexBot, hoje offline)
Tese central: é um **motor de agregação em escala comprimida**, não de precificação. Bugs históricos eram de unidade/sinal/perspectiva, não de BS. Arquitetura gira em torno de kernel puro `core/conventions.py` (fonte única compilável — `test_no_magic_signs.py` quebra o build se outro arquivo tiver literais de convenção).

## Estado DEFINITIVO das convenções (27/Jul, Fase 1 FECHADA E ACEITA, 70 testes)
- `GEX_SPOT_EXPONENT = 2` [CALIBRADO] — REVERTIDO de 1. b=2 acerta razão cross-ticker (~8% erro), b=1 erra 45×. Premissa antiga de OI INVERTIDA: NDX tem 112× MENOS OI que QQQ (87.661 vs 9.818.659), não mais. Fragilidade: só 07-15 tem os 2 tickers no mesmo dia.
- `CONTRACT_MULT_AGGREGATE = 1.0` (×100 só em orderflow). `EXPOSURE_NORMALISER` INDETERMINADO (sentinela que FALHA em runtime sem allow_uncalibrated=True). `VANNA_VOL_INCREMENT=0.01` NÃO VALIDADO (output sempre carrega `vanna_charm_unvalidated=True`). `STATE_FACTOR=0.25` REFUTADO como constante (mantido só p/ classificador reconhecer padrão).
- Basis NDX→NQ ADITIVO (resíduo único mod 5, passos 5/10/25). `SUPPORTED_TICKERS={NQ_NDX,NDX,QQQ}` allowlist que BARRA em runtime. Array opaco `[b0,b1,b2]` = `opaque_0/1/2` (H_A DTE / H_B lag / H_C call-put-net TODAS refutadas em 382.020 strikes, PROIBIDO nomear c/ semântica). val1/val2 são IV (100% em 63.881 strikes). Liquidez zero-gamma = UNIÃO (OR), nunca interseção.
- Padrão proveniência obrigatório: `[CALIBRADO]` (data/n/corpus/evidência/refutado/revisar-se) vs `[DERIVADO]`.

## Itens da Seção 8
Resolvidos: 1 (expoente→2), 3 (basis aditivo), 4 (state≠0,25), 8 (ingest/cboe.py testado contra CBOE real — 16.418 contratos _NDX 100% parseados). Abertos: 2 (magnitude vanna/charm), 5 (semântica array opaco), 6 (corpus QQQ fraco), 7 (sem chain CBOE crua pareada por timestamp). API de referência bloqueada por aprovação HWID pendente desde 28/Jul.

## 🆕 NOVO VETOR — Addon NT8 híbrido (arquivo "Projeto Opus Indicador.txt", 30/Jul)
Opus 5 já entregou Fase 1 (análise arquitetural) e **AGUARDA CONFIRMAÇÃO** p/ gerar fases 2–4. Ideia: reaproveitar scaffolding NT8/UI/SQLite do addon open-source `gamma-vanna-charm` (fork antrack01), mas substituir motor de inferência flow-implied pelos níveis posicionais do cboe_server_next (produtor: `validador_pregao.py --emit-levels-txt`).

Princípio: POSIÇÃO ≠ MAGNITUDE. Arquivo JSON carrega só strike por tipo de nível + histórico curto (5–10 leituras), nunca exposição absoluta. `EXPOSURE_NORMALISER` indeterminado => histograma/espessura-por-força fora de escopo.

Recomendação Opus 5: **NÃO fazer fork literal** — projeto novo (NT8 Indicator, não Addon), copiando só scaffolding render/UI dos cards. 5 componentes: LevelFileSource→LevelStore→ZoneLifecycleClassifier→GammetricRenderer→AuditLog. Decisão depende de [VERIFICAR] se no repo real o motor está atrás de interface (IExposureProvider) — se sim, híbrido literal fica trivial.

3 achados que mudam o desenho:
1. Painel Gammetric (regime Net GEX) é parcialmente reproduzível só com SINAL (invariante à escala) → adicionar `regime:{gex_vol_sign,gex_oi_sign}` ao JSON.
2. "Building/Stable/Unwinding" do addon é semântica de magnitude (inobservável c/ só posição) → substituir por `ZoneLifecycleState {Pinned,Drifting,Jumped,Conditional,Stale}`.
3. Schema JSON sub-especificado vs CSV → chave explícita `{family,side,basis,chain,period}` em vez de nomes-compostos; também elimina ambiguidade da palavra "state" (LongExpiryLevel vs ZoneLifecycleState).

Alerta price space: addon NÃO converte NDX→NQ (plantaria fator de escala em C#). Produtor emite preço já no espaço do gráfico (`price_space:"NQ_FUT"`, `basis`, `flags.degraded`, `flags.vanna_charm_unvalidated`). MIT: preservar LICENSE + copyright + NOTICE; não chamar produto de "Gammetric" (marca de terceiro).

3 perguntas que Opus 5 fez e precisam resposta p/ destravar fases 2–4: (a) aceita regime(sinal)+price_space+chave{family,side,basis,chain,period}? (b) aceita ZoneLifecycleState no lugar de Building/Unwinding? (c) greenfield ou fork literal (se tiver o tree do repo, colar)?

## Próximos passos plausíveis
Definir se a tarefa de hoje é (1) responder às 3 perguntas do Opus 5 e destravar fases 2–4 do addon NT8, (2) retomar Fase 2+ do cboe_server_next (greeks/exposure/levels/basis), ou (3) montar captura pareada CBOE (se API de referência voltou — verificar na abertura). Ver [[omniroute-provedores-2026-07-25]] p/ provedores de modelo.
