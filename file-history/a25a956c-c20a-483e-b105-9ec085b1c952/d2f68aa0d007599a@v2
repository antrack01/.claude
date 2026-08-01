---
name: sessao-20jul2026
description: Sessão de 20/Jul/2026 — correções no cboe_server_v2
metadata: 
  node_type: memory
  type: project
  originSessionId: a25a956c-c20a-483e-b105-9ec085b1c952
  modified: 2026-07-20T16:40:52.481Z
---

# Sessão 20/Jul/2026 — cboe_server_v2

## O que foi feito
- `CSV_HEADER` corrigido para 52 campos (SPEC.md §3) com `id`, `zero_gamma`, `mpos_*`, `state_*`
- `build_chain_strikes` e `build_greeks_strikes` agora incluem `ticker` e `id`
- NQ chain_strikes escalados pelo ratio QQQ→NQ via `_scale_chain_strikes_nq()`
- `zero_gamma` nos chain_strikes corrigido (não mais igual ao spot)
- `update_dataset()` agora aceita `None` para evitar records vazios `{}`
- `write_csv()` agora escreve `one_dexoflow`, `one_gexoflow`, `one_cvroflow` com valores reais
- Contador global `_id_counter` para gerar IDs sequenciais
- `min_dte`/`sec_min_dte` propagados do QQQ para NQ_NDX
- Atalho .bat criado em `D:\SPECT\RTI-Local\novo-servidor\Iniciar Servidor RTI.bat`

## Estado atual
- Servidor HTTP rodando em `127.0.0.1:8081`
- `NQ_NDX.csv` com 52 campos, 13+ records de hoje (2026-07-20)
- Orderflow HTTP com formato idêntico à API real (40 campos + id)
- chain_strikes HTTP com ticker, id, zero_gamma correto, strikes NQ escalados

## Problemas NÃO resolvidos
1. **RT_GammaLevels_Local** — NÃO está lendo o CSV (`records=0` no diag). Causa desconhecida. CSV tem dados, formato 52 campos, mas o indicador C# retorna 0 records
2. **RTOptionsSentiment_Local** — conecta no HTTP (`LoadFromServer()`) e mostra "Cloud 16 recs" — dados divergentes do original
3. Valores de `zvanna`/`ovanna` ~270x maiores que API original (suspeita: fórmula BS sem divisor)
4. `RetailTraderPointV3_Local.cs` (linha 686) tem `"☁ Cloud | Spot: {0:F2} | {1} recs | New: {2}"` — este é o indicador que mostra dados da nuvem

## Próximos passos sugeridos
- Debuggar por que RT_GammaLevels_Local retorna records=0 com CSV válido
- Comparar valores numéricos com capturas em `D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\`
- Ajustar escala de vanna/charm se necessário

## Arquivos importantes
- Server: `D:\SPECT\RTI-Local\novo-servidor\cboe_server_v2.py`
- SPEC: `D:\SPECT\RTI-Local\Projeto new server\SPEC (4).md`
- Indicadores: `C:\Users\spect\Documents\NinjaTrader 8\bin\Custom\Indicators\`
- Diag: `D:\SPECT\RTI-Local\gamma_diag.txt`
- [[projeto-novo-servidor]]
