# Plano: Reconstrução do cboe_server_v2

## Contexto

Os dois indicadores NinjaTrader locais (`RetailTraderPointV3_Local` e `RT_OptionsSentiment_Local`)
funcionam perfeitamente contra a API real (`134.209.228.88:8080`). O proxy que injeta HWID/license_key
está operacional. O `cboe_server_v2` deve replicar essa API localmente para eliminar a dependência
externa.

O servidor atual (`cboe_server_v2_LIVE_20260715.py`) tem 2386 linhas, 3 meses de patches incrementais,
e NUNCA replicou a API corretamente. Causa raiz: múltiplos multiplicadores (NET_GEX_MULT, CONTRACT_MULT),
cálculos com viés das tentativas anteriores, e falta de alinhamento com o formato exato da API.

## Fontes Autorizadas (único viés permitido)

1. `D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\` — JSONs capturados da API real (ground truth)
2. `D:\SPECT\RTI-Local\Projeto new server\SPEC (4).md` — contrato de campos e regras
3. `D:\SPECT\RTI-Local\Projeto new server\DESIGN.md` — arquitetura em 6+1 camadas
4. `D:\SPECT\RTI-Local\Projeto new server\gexbot.spec3.yaml` — spec oficial (usar com ressalva: greeks como int32 contradiz captures que mostram float)

**O que NÃO usar (para evitar viés):**
- Patches antigos (B1-B4, PATCH#FASE1-B2C, etc.)
- Descrições de bugs corrigidos/rejeitados em sessões anteriores
- `comparar_ground_truth_spect.py`, `consolidate_api_data_v6.py`, scripts de decodificação
- Qualquer código de cálculo do servidor atual que não esteja validado contra captures

## Estratégia

### Fase 1: Extrair schema exato da API dos captures

Antes de escrever código novo, documentar o schema real:

**orderflow** (40 campos — NENHUM state_*, NENHUM major field):
```
id, timestamp, datetime, date, ticker, spot,
z_mlgamma, z_msgamma, o_mlgamma, o_msgamma,
zero_mcall, zero_mput, one_mcall, one_mput,
zcvr, ocvr, zgr, ogr, zvanna, ovanna, zcharm, ocharm,
agg_dex, one_agg_dex, agg_call_dex, one_agg_call_dex, agg_put_dex, one_agg_put_dex,
net_dex, one_net_dex, net_call_dex, one_net_call_dex, net_put_dex, one_net_put_dex,
dexoflow, one_dexoflow, gexoflow, one_gexoflow, cvroflow, one_cvroflow
```

**classic_majors** (12 campos, com `period` = "zero" ou "full"):
```
id, timestamp, datetime, date, ticker, period, spot,
zero_gamma, mpos_vol, mpos_oi, mneg_vol, mneg_oi, net_gex_vol, net_gex_oi
```

**state_majors** (9 campos, com `period`):
```
id, timestamp, datetime, date, ticker, period, spot,
zero_gamma (sempre 0.0 nos captures), mpos_vol, mneg_vol, net_gex_vol
```

**chain_strikes** (com `chain_type` = "classic"/"state", `strikes_json` array aninhado):
```
[[strike, val1, val2, [extra...]], ...]
```

**greeks_strikes** (com `greek_type` = "delta"/"gamma"/"vanna"/"charm"):
```
[[strike, val1, val2, netValue, [d1,d2,d3], extra, null], ...]
```

### Fase 2: Reescrever o núcleo de cálculos

MANTER a infraestrutura existente (não reescrever do zero):
- `fetch_cboe_chain()` — conexão OpenBB CBOE
- `prepare_chain()` — pivot e normalização
- HTTP handler (`CBOEServerHandler`) — endpoints, routing
- `write_csv()` — escrita CSV e dataset
- `update_dataset()` — população do dataset em memória
- `get_nq_ratio()`, `scale_levels_to_nq()` — scaling QQQ→NQ

REESCREVER o núcleo de cálculos (Camada 3 do DESIGN):
- `calc_gex_levels()` — alinhar com SPEC fórmula por fórmula
- `calc_overnight_levels()` — separado de DTE-filtered (regra: o_mlgamma ≠ z_mlgamma)
- `FlowCalculator` — recalcular zgr/ogr/zcvr/ocvr como delta de exposure entre ciclos
- `calc_second_order_greeks()` — vanna/charm sem multiplicadores
- **NOVO**: `calc_chain_strikes()` — gerar strikes_json no formato exato
- **NOVO**: `calc_greeks_strikes()` — gerar strikes_json no formato exato
- **NOVO**: `calc_classic_majors()` — gerar registros period="zero" e period="full"
- **NOVO**: `calc_state_majors()` — gerar registros period="zero" e period="full"

### Fase 3: Validação campo a campo contra captures

Cada campo do servidor local deve ser comparado com o capture da API real.
Usar `validate_output()` expandido para testar cada campo individualmente.
Critério de aceitação: erro < 5% para campos de nível (preço) e < 10% para flows.

### Fase 4: Integração com o proxy

O servidor deve rodar na mesma porta 8081 do proxy atual, ou em porta separada
(8082) e o proxy faz fallback: tenta API real primeiro, se falhar usa cboe_server.

## Arquivos críticos a modificar

- `D:\SPECT\GBX-ORIGIN-V3\cboe_server_v2_LIVE_20260715.py` — servidor atual (base para refatorar)
- `D:\SPECT\RTI-Local\Projeto new server\SPEC (4).md` — contrato de referência
- `D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\*.json` — ground truth para validação

## Verificação

1. Rodar servidor local
2. `curl http://127.0.0.1:8081/indicator-api?action=validate` → `{"status":"ok"}`
3. `curl http://127.0.0.1:8081/indicator-api?action=data&tables=orderflow&last=1&ticker=NQ_NDX` → 40 campos no formato correto
4. `curl http://127.0.0.1:8081/indicator-api?action=data&tables=classic_majors&ticker=NQ_NDX` → 12 campos com period
5. `curl http://127.0.0.1:8081/indicator-api?action=data&tables=chain_strikes&ticker=NQ_NDX` → strikes_json no formato array
6. Comparar cada campo numérico com capture da API (script de diff automático)
7. Testar no NinjaTrader: ambos os indicadores devem mostrar gráfico IDÊNTICO ao da API real
