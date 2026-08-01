---
name: startup-guide
description: PONTO DE PARTIDA DIÁRIO — Arquivos e ordem de leitura para retomar contexto completo do cboe_server_v3 sem perder nada
metadata: 
  node_type: memory
  type: reference
  date: 2026-07-24
  originSessionId: cdb463fb-c3f4-4308-b003-0b0009fc8093
  modified: 2026-07-25T02:44:52.805Z
---

# ⚠️ STARTUP DIÁRIO — LEIA ANTES DE QUALQUER ALTERAÇÃO

## Como usar este guia
Todo início de sessão, leia os arquivos na ORDEM abaixo para recuperar o contexto completo.
**NÃO pule nenhum** — cada um contém decisões críticas que evitam retrabalho.

---

## 📋 ORDEM DE LEITURA OBRIGATÓRIA

### Passo 1 — Índice geral de memórias
```
C:\Users\spect\.claude\projects\C--Users-spect--claude\memory\MEMORY.md
```
Lista TODOS os documentos disponíveis com descrição. Comece por aqui.

### Passo 2 — Projeto (visão geral)
```
D:\SPECT\segundo-cerebro\memory\projects\cboe-server-v2.md
```
Arquitetura, endpoints, status atual, pendências.

### Passo 3 — Referência técnica da API (contrato)
```
D:\SPECT\segundo-cerebro\memory\projects\api-gexbot-referencia.md
```
Formatos EXATOS de cada endpoint. Campos, tipos, fórmulas. Correções aplicadas por data.

### Passo 4 — Sessão MAIS RECENTE (estado atual)
```
D:\SPECT\segundo-cerebro\memory\sessions\sessao-24jul2026-ntdataexporter.md
```
**DocumentO MESTRE (24/Jul v3.2 noite)** — Patch NTDataExporter (+30 commits):
- Reflexão: leitura de indicadores NT8 sem CSV ✅
- Suporte: RetailTraderPointV3_Local + RetailTraderPointV3 (originais) ✅
- Suporte: RT_OptionsSentiment_Local + RetailTraderOptionsVolumeV3 ✅
- ChartLabel: arquivos separados por chart (rti vs orig) ✅
- Server.js: endpoint /api/compare (RTI vs Original lado a lado) ✅
- Corrigido: C# 6/7 features não suportados pelo compilador NT8 ✅
- Corrigido: JSON trailing commas, ChartObject cast, NinjaScript reflection ✅

### Passo 5 — Sessões ANTERIORES (evolução)
Leia em ordem cronológica para entender POR QUE cada decisão foi tomada:

```
D:\SPECT\segundo-cerebro\memory\sessions\sessao-24jul2026-resume.md
```
- Sessão 24/Jul manhã (7 correções: sint32 scale, CONTRACT_MULT, ratio diário, Barchart removido)
- ⚠️ zgr delta REVERTIDO na sessão da tarde (24/Jul v2)

```
D:\SPECT\segundo-cerebro\memory\sessions\sessao-23jul2026-resume.md
```
- Entry swap confirmado, NQ spot cache, net_gex_vol≠oi, greeks 7 elem, df_0dte fix

```
D:\SPECT\segundo-cerebro\memory\sessions\sessao-22jul2026-noite.md
```
- Fix string→float types no orderflow
- Pré-load CSV com tipos corretos
- strikes_json como STRING (ParseFlatJson fix) — **NUNCA reverter**
- NetValue normalizado [-200, 200] pixels — **NUNCA reverter**
- greeks_strikes com inner array [0,0,0] — **NUNCA reverter**

```
D:\SPECT\segundo-cerebro\memory\sessions\sessao-22jul2026-tarde.md
```
- Timestamp Unix (ISO→int) no poll endpoint
- major_* scaling NQ
- greeks_majors e chain_levels adicionados ao dataset
- Sleep 60s → threading.Event (reload imediato)
- Tipos corretos (id=int, timestamp=int, spot=float) — **NUNCA reverter**

```
D:\SPECT\segundo-cerebro\memory\sessions\sessao-21jul2026-resume.md
```
- zgr NÃO é delta EMA — é exposição ABSOLUTA ✅ (confirmado v2)
- gexoflow/dexoflow são imbalance-based (não delta)
- FlowCalculator reestruturado

```
C:\Users\spect\.claude\projects\C--Users-spect--claude\memory\entry-swap-fix-23jul.md
```
- entry[1]=net_gex_vol, entry[2]=net_gex_oi — confirmado via captures
- **NUNCA reverter**

---

## 📊 EVOLUÇÃO COMPLETA (20/Jul → 24/Jul v2)

| Data | Sessão | O que foi feito | Estado |
|:----:|--------|----------------|:------:|
| 20/Jul | — | CSV_HEADER 52 campos, NQ scaling inicial, zero_gamma fix | ⚠️ Base |
| 21/Jul | manhã+tarde | zgr/zcvr absolutos, gexoflow ativado, FlowCalculator, fórmulas GexBot validadas | ✅ |
| 22/Jul | manhã | NDX real flows, calibração 19.3×, vanna dealer perspective, poll ISO→int | ✅ |
| 22/Jul | tarde | Formato response (int/float), zero_gamma volume-based, greeks_majors, chain_levels, threading.Event | ✅ |
| 22/Jul | noite | string→float, pre-load CSV, strikes_json string, NetValue pixels, greeks format, NT mapeamento | ✅ |
| 23/Jul | manhã | Entry swap, NQ spot cache, net_gex_vol≠oi, greeks 7 elem, df_0dte fix, clip removal | ✅ |
| 24/Jul | manhã | 7 correções (sint32 scale, zgr delta, CONTRACT_MULT, BUG B1, vanna sign, ratio, Barchart removido) | ⚠️ zgr delta REVERTIDO |
| 24/Jul | tarde v2 | zero_gamma CUMSUM+all DTEs+clamp, zgr absoluto, NDX chain_strikes, vanna dealer perspective, dead code | ✅ FINAL |
| 24/Jul | noite v3.1 | 8 correções: filtro strikes ±2%, SINT32 chain_strikes, state/zero fix, zgr all-DTE, calibração NDX zgr=0.9, NDX flow scaling, NT8 indicator analysis | ✅ ATIVO |
| **24/Jul** | **noite v3.2** | **✅ Patch NTDataExporter: reflexão, comparação RTI vs Originais, server.js /compare** | **✅ ATIVO** |

---

## 🚫 REGRAS ABSOLUTAS (NUNCA ALTERAR)

| Regra | Motivo | Documento de origem |
|-------|--------|-------------------|
| strikes_json como STRING | ParseFlatJson não lê arrays aninhados | [[sessao-22jul2026-noite]] |
| NetValue normalizado [-200,200] | barLen da fórmula NT | [[sessao-22jul2026-noite]] |
| entry[1]=net_gex_vol | Confirmado via captures API | [[entry-swap-fix-23jul]] |
| greeks_strikes 7 elementos | ParseGreekStrikeEntry espera 7 | [[sessao-22jul2026-noite]] |
| id=int, timestamp=int, spot=float | Contrato da API | [[sessao-22jul2026-tarde]] |
| **zgr/zcvr são exposições ABSOLUTAS** | 697 captures: não oscilam em zero, média ≠ 0 | [[sessao-24jul2026-resume-v2]] |
| **zero_gamma = CUMSUM + all DTEs + clamp 3%** | Conforme cboe-server-v2.md §Fórmulas | [[sessao-24jul2026-resume-v2]] |
| **Chain_strikes NQ usa NDX (não QQQ)** | NDX tem step $8.3 (igual API) vs QQQ $205 | [[sessao-24jul2026-resume-v2]] |
| NUNCA reaplicar calibração 19.3× | Era compensação de bugs já corrigidos | [[sessao-24jul2026-resume]] |
| REGRA RATIO-1: NUNCA reatribuir RATIO_NDX_QQQ_FALLBACK automaticamente | Ratio é CONFIGURAÇÃO do usuário (código ou --ratio) | [[sessao-24jul2026-resume]] |
| **SINT32 dentro de build_chain_strikes** (GEX/9, DEX/113) | Escala compacta pro ladder NT8; inner[0] precisa magnitude razoável | [[sessao-24jul2026-noite]] |
| **Filtro strikes ±2% do spot no ladder** | API original serve ~127 strikes em banda ±2%; NT8 ladder fica disperso sem | [[sessao-24jul2026-noite]] |
| **Calibração zgr separada QQQ/NDX**: QQQ=/9, NDX=/0.9 | ORIG usa S² pra zgr (10× ogr); scale /9 só funciona pra ogr | [[sessao-24jul2026-noite]] |
| **NT8 ladder só lê inner[0] (NetValue)** — inner[1..5] ignorados | ParseChainStrikeEntry + DrawLadder só usam Strike e NetValue | [[sessao-24jul2026-noite]] |

---

## 📁 ARQUIVO DO SERVIDOR
```
D:\SPECT\RTI-Local\novo-servidor\barchart_integration\cboe_server_v3.py
```
**~3300 linhas.** Contém TODAS as correções de 20/Jul a 24/Jul v3.1 (noite).

---

## ❓ O QUE FAZER SE...

### ...o ladder não renderizar
1. NT está recebendo dados? Verificar `chain_strikes` no endpoint
2. `strikes_json` é string? Verificar tipo no HTTP response
3. NetValue está em [-200,200]? Verificar inner[0]
4. Se tudo OK → RT pode precisar de restart (Rithmic/conexão)

### ...os valores não baterem com a API
1. Comparar usando query manual
2. Verificar se é diferença esperada (QQQ scaling para níveis)
3. Se for campo novo não documentado → capturar e documentar

### ...o servidor crashar
1. Verificar `/tmp/server_v3.log`
2. Verificar se outro processo ocupou a porta 8081
3. `taskkill //F //PID <pid>` para matar processo antigo
4. Reiniciar com `python cboe_server_v3.py --refresh 60`
