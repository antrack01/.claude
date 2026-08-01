# Plano: Corrigir dispersão e escala do ladder NQ_NDX (chain_strikes)

## Contexto

Após a mudança de strikes QQQ→NDX em `build_chain_strikes`/`_scale_chain_strikes_nq` (_sessão 24/Jul v2_), o ladder NQ_NDX continua **muito disperso visualmente** no gráfico NT8, e os níveis long/short e o indicator de option-sentiment aparecem "chão". Fizemos uma **varredura comparativa total** entre as capturas pareadas da API original e do nosso servidor de 24/Jul (`D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captura_continua\2026-07-24`, 849 pares `orig_*`/`nosso_*`), validada em 4 timestamps distintos (11:25, 13:21, 14:34, 15:58).

**Resultado esperado:** ladder NQ_NDX com ~127 strikes numa faixa ±2% do spot (denso, centrado), valores GEX/DEX em escala compacta (~milhares/centenasmil → centenas/dezenas), majors major_pos_vol/neg_vol próximos do original, e o indicator de option sentiment distinguindo call/put em níveis diferentes.

## Achados (varredura, validada em 4 timestamps)

Comparação `classic_majors` NQ_NDX period=zero (orig 112554):

| campo           | ORIGINAL      | NOSSO             | diff / problema |
|-----------------|---------------|-------------------|-----------------|
| spot            | 28415         | 28271             | -143 (defasado) |
| zero_gamma      | 28499         | 28413             | -86 (ok)        |
| mpos_vol (major+)| 28637        | 28487             | -150 (distante) |
| mneg_vol (major-)| 28157        | 28240             | +82  (distante) |
| net_gex_vol     | -1334         | -22435            | **16× errado**  |
| net_gex_oi      | -984          | -37305            | **38× errado**  |

Comparação `chain_strikes` NQ_NDX classic/zero:

| métrica            | ORIGINAL                | NOSSO                  |
|--------------------|-------------------------|------------------------|
| strike count       | ~127                    | ~530                   |
| strike range       | 27858 → 28978 (±2%)    | 8442 → 45967 (±65%!)   |
| inner array length | **5**                   | **6**                  |
| inner sample       | [-94.8,-81.65,-58.8,...]| [NetValue, 3016, **136447**, 11576, ...] |
| zero_gamma (state/zero) | **0.0**           | 28345                  |

### Bugs identificados

- **BUG 1 — Sem filtro de strikes próximos ao spot no output ladder.** `build_chain_strikes` emite todos os strikes do `df` (NDX chain completa, ~530 strikes), sem restrict a banda ±2% do spot. É a causa primária do "muito disperso". Original mantém só ~127 strikes em ±2%.
- **BUG 2 — Formato inner array tem 6 elementos, API tem 5.** Nosso: `[NetValue, call_gex, put_gex, call_dex, put_dex, net_dex]`. Original: 5 elementos (semântica exata sob dedução pelo Explore agent #1).
- **BUG 3 — Escala GEX/DEX do chain_strikes sem divisão SINT32.** `build_chain_strikes` computa `call_gex = call_gamma × call_oi × spot × 0.01` (dólar bruto, ~136k). O scale SINT32 (`/9` GEX, `/113` DEX) é aplicado só em `levels_z`/`levels_o` (orderflow), **NÃO** no inner de chain_strikes. E `_scale_chain_strikes_nq` ainda **multiplica** por `ratio` (~41) piorando. Causa "option sentiment chão" e long/short strikes fora.
- **BUG 4 — spot NQ defasado.** orig=28415, nosso=28271 (~ -143). Provável cache de bridge/yfinance ou ratio congelado de manhã divergiu do NQ=F intraday.
- **BUG 5 — majors major_pos_vol/major_neg_vol distantes.** Decorre do spot defasado (BUG 4) + strikes não filtrados (BUG 1) alterando o argmax.
- **BUG 6 — zero_gamma em state/zero deveria ser 0.** Original zera explicitamente no record state/zero.

> Detalhes finos (semântica exata dos 5 elementos do inner; pontos exatos de inserção do filtro e da divisão SINT32; confirmação do caminho state/zero) — pendentes do resultado dos 2 Explore agents em andamento.

## Decisões/regras a observar

- **NÃO reverter**: `entry[1]=net_gex_vol`, `entry[2]=net_gex_oi`; `strikes_json` como STRING; NetValue normalizado [-200,200]; SINT32 scales 9.0/113.0 já validados para `levels`. (Regras absolutas.)
- Chain_levels ordena por `s[1]` (vol) — validado na prática (item 4 da sessão anterior).
- Ratio QQQ→NQ congelado por dia.

## Pontos de inserção confirmados (Explore agent #2)

As 3 correções estruturais centralizam numa única função, `build_chain_strikes` (~L1520-1672):

1. **BUG 1 — filtro ±2% de strikes**: inserir entre **L1585** (`grouped.sort_values("strike")`) e **L1598** (`for _, r in grouped.iterrows()`). Filtrar `grouped` a strikes dentro de ±2% do spot ANTES do loop de emissão. Centraliza QQQ + NQ_NDX (ambos os caminhos passam por `build_chain_strikes`).
   - Nota: NDX chain tem step ~$8-10 em ~127 strikes perto do spot; QQQ tem step $0.5 em ~265 strikes. Após escalar por `ratio`, o passo NQ fica adequado. O filtro resolve o "530 strikes em ±65%".

2. **BUG 3 — divisão SINT32 no inner**: inserir dentro do loop em **L1604-1616** (antes do `strikes_arr.append`), dividir os valores do inner pela escala correspondente:
   - `inner[1]` (call_gex), `inner[2]` (put_gex) → `/ SINT32_GEX_SCALE_QQQ` (9.0)
   - `inner[3]` (call_dex), `inner[4]` (put_dex) → `/ SINT32_DEX_SCALE_QQQ` (113.0)
   - `entry[1]` (net_gex_vol), `entry[2]` (net_gex_oi) → `/ SINT32_GEX_SCALE_QQQ`
   - `_scale_chain_strikes_nq` continua multiplicando por `GEX_RATIO`/`DEX_RATIO` (necessário para o scaling QQQ→NQ). Efeito combinado: `raw / SINT32 × ratio` = escala compacta da API.
   - **Open question**: SINT32_GEX_SCALE_QQQ (9.0) foi calibrado para `levels` (orderflow majors). É o mesmo fator para os valores per-strike do ladder? Confirmar empiricamente contra o original (chave: `inner` deve ordem ~centenas, não 136k).

3. **BUG 6 — zero_gamma(state/zero)=0**: inserir após **L1596** (bloco de clamp 3% do zero_gamma):
   ```python
   if chain_type == "state" and period == "zero":
       zero_gamma = 0.0
   ```

## Legado confirmado pelo código NT8

**`RetailTraderPointV3_Local.cs`** (ladder lateral) — `ParseChainStrikeEntry` (L789-813) e `DrawLadder` (L1687-1757):

- Lê apenas `s.Strike` (posição vertical no gráfico) e `s.NetValue` = `arrParts[0]` = `inner[0]` (comprimento e cor da barra).
- **NÃO lê** `Value1`, `Value2`, nem os demais elementos internos.
- Portanto **BUG 2 (formato 5 vs 6 elem) NÃO afeta o ladder** — só `inner[0]` importa.
- `barLen = |NetValue| * 0.01 * widthPct` → NetValue deve estar em ~[-200,200] pixels (NOSSO É) MAS o NetValue é `call_gex - put_gex` em dólar bruto sem SINT32 → para strikes ATM fica ~0.00036 e a normalização [-200,+200] falha.

**`RT_OptionsSentiment_Local.cs`** — `ProcessRecord` (L282-347), `GetCallPutValues` (L464-481):

- Lê `zgr`, `gexoflow`, `agg_call_dex`, `agg_put_dex`, etc. do `orderflow` via HTTP.
- Default `GammaImbalance` mode usa `zgr` como valor líquido único (positive=call, negative=put).
- Normalização 0-100% em OnBarUpdate (L517-529).
- Comparação ORIG vs NOSSO: `agg_call_dex` quase correto (-662 vs -624, 6%), mas `agg_put_dex` 3× errado (+665 vs +2071), `zgr` 35× errado (-410 vs -12).

## Pendências resolvidas (após análise NT8)

| Item | Status | Decisão |
|------|--------|---------|
| BUG 1 (filtro strikes) | ✅ Confirmado, precisa implementar | Inserir dentro de `build_chain_strikes` entre L1585-L1598 |
| BUG 2 (formato inner 5/6) | ✅ **NÃO AFETA O LADDER** | NT8 só lê inner[0] — ignorar este BUG |
| BUG 3 (escala GEX/DEX no chain_strikes) | ✅ **RAIZ DO PROBLEMA** | Inserir divisão SINT32 dentro de `build_chain_strikes` ANTES de computar NetValue (L1604-1616) |
| BUG 4 (spot NQ) | ⚪ Baixa prioridade | Gap 143 é tolerância de snapshot; spot NT8 vem do Rithmic |
| BUG 5 (majors distantes) | ⚪ Resolverá com BUG 1+3 | Confirmar após correção |
| BUG 6 (zero_gamma state/zero=0) | ✅ Confirmado | Inserir após L1596 |
| Sentiment opção | ⚪ Pendente de validação | Comparar captura orig vs nosso para decidir AggregatedDelta vs GammaImbalance + escala correta de zgr/agg_put_dex |

## Estratégia de correção

### 1. Correções no servidor (`cboe_server_v3.py`) — prioridade ALTA

#### 1a. Aplicar SINT32 scale DENTRO de `build_chain_strikes`
**Onde:** No loop de emissão (L1598-1616), ANTES do `strikes_arr.append`
**O quê:**
```python
# Dividir por SINT32 scale ANTES de computar o NetValue
call_gex_s = float(r["call_gex"]) / SINT32_GEX_SCALE_QQQ
put_gex_s  = float(r["put_gex"])  / SINT32_GEX_SCALE_QQQ
call_dex_s = float(r["call_dex"]) / SINT32_DEX_SCALE_QQQ
put_dex_s  = float(r["put_dex"])  / SINT32_DEX_SCALE_QQQ
net_dex_s  = call_dex_s + put_dex_s
net_value  = call_gex_s - put_gex_s   # inner[0] agora em escala compacta
```
`_scale_chain_strikes_nq` continuará multiplicando GEX por `ratio` (~1.006 NDX→NQ, ~41 QQQ→NQ) e DEX por 0.2×ratio. O efeito combinado fica `raw/SINT32 × ratio` ≈ escala compacta da API.

**Efeito:** inner[0] deixa de ser ~0.00036 e passa a ser ~dezenas, a normalização [-200,200] funciona.

#### 1b. Filtrar strikes a ±2% do spot em `build_chain_strikes`
**Onde:** Entre L1585 (sort_values) e L1598 (loop de emissão)
**O quê:**
```python
# Filtrar strikes a ±2% do spot (alinhado com API original)
strike_band = spot * 0.02
grouped = grouped[(grouped["strike"] >= spot - strike_band) & 
                  (grouped["strike"] <= spot + strike_band)]
```
**Efeito:** ~127 strikes (vs 530), range ±2% do spot. Alinhado visualmente com original.

#### 1c. zero_gamma=0 para state/zero
**Onde:** Após L1596 (bloco de clamp zero_gamma)
**O quê:**
```python
if chain_type == "state" and period == "zero":
    zero_gamma = 0.0
```

### 2. Correção no sentimento (`RT_OptionsSentiment_Local.cs`) — PRIORIDADE MÉDIA

Comparar captura original vs nosso para decidir qual DataSource usar:
- Se original usa `agg_call_dex` / `agg_put_dex` separadamente → trocar default para `AggregatedDelta`
- Se original usa `zgr` → ajustar escala SINT32 do zgr (fator atual 9 parece ser 35)

**Decisão pendente:** analisar um frame da captura original que mostre dados de múltiplos momentos para ver se o gráfico de sentiment do original tem variação contínua (AggregatedDelta) ou binária positiva/negativa (GammaImbalance).

### 3. Verificação

1. **Servidor**: `python cboe_server_v3.py --refresh 60`
2. **Dump de chain_strikes NQ_NDX** e comparar com orig_*.json pareado:
   - strike count: ~120-130
   - strike range: spot ±2%
   - inner[0] (NetValue): magnitude dezenas a centenas
   - zero_gamma(state/zero): 0.0
3. **Dump de orderflow NQ_NDX** e comparar orig vs nosso:
   - agg_call_dex, agg_put_dex: diferença <10%
   - zgr: diferença <30% (SINT32 recalibrado)
4. **NT8**: ladder deve mostrar barras densas, centradas, com NetValue visível
5. **Option sentiment**: call/put devem aparecer em níveis distintos

## Verificação

1. Reiniciar servidor: `python cboe_server_v3.py --refresh 60`.
2. Disparar dump de `chain_strikes` para NQ_NDX e comparar com um `orig_*` do mesmo horário:
   - strike count ~120-130 (não 530)
   - strike range em ±2% do spot
   - inner com 5 elementos (se aplicável) e valores na ordem de centenas/dezenas (não 136k)
   - zero_gamma(state/zero)=0
3. Comparar `classic_majors` NQ_NDX major_pos_vol/major_neg_vol vs original: diff < 50 pontos.
4. No NT8: ladder deve aparecer denso/centrado e option-sentiment distinguindo call vs put em níveis distintos.
