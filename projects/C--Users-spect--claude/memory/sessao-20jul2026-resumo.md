---
name: sessao-20jul2026-resumo
description: Resumo final da sessão de 20/Jul/2026 — 524 mensagens
metadata: 
  node_type: memory
  type: project
  originSessionId: a25a956c-c20a-483e-b105-9ec085b1c952
  modified: 2026-07-20T18:35:34.103Z
---

# Sessão 20/Jul/2026 — cboe_server_v2 (524 mensagens)

## O que foi feito e está funcionando

### Servidor (D:\SPECT\RTI-Local\novo-servidor\cboe_server_v2.py)
- ✅ Servidor HTTP rodando em `127.0.0.1:8081`
- ✅ CSV `NQ_NDX.csv` com 52 campos (formato SPEC.md §3) em D:\SPECT\RTI-Local\
- ✅ `sample_gamma_levels.csv` gerado automaticamente (concatena NQ_NDX + QQQ)
- ✅ Atalho `Iniciar Servidor RTI.bat` na pasta do server + atalho no desktop

### chain_strikes
- ✅ Campo `ticker` adicionado (QQQ / NQ_NDX) — permite filtro por ticker
- ✅ Campo `id` adicionado (sequencial)
- ✅ Campo `zero_gamma` corrigido (não mais igual ao spot)
- ✅ Strikes NQ escalados pelo ratio 41.155 (QQQ→NQ)
- ✅ Campos `timestamp`, `datetime`, `date` adicionados (igual à API real)

### greeks_strikes
- ✅ Campo `ticker` adicionado
- ✅ Campo `id` adicionado
- ✅ Campos `timestamp`, `datetime`, `date` adicionados

### orderflow (HTTP dataset)
- ✅ Formato de 40 campos idêntico à API real
- ✅ Campo `id` no início
- ✅ Sem campos extras (zero_gamma, mpos_*, state_*, etc.)
- ✅ Sem records vazios `{}`

### CSV (write_csv)
- ✅ `id` como primeiro campo
- ✅ Todos os campos SPEC.md §3: `zero_gamma`, `mpos_*`, `state_*`, `min_dte`, `sec_min_dte`
- ✅ Flows `one_*` com valores reais (não hardcoded "0")

### write_csv → update_dataset
- ✅ `update_dataset()` aceita `None` em vez de `{}` (evita records vazios)
- ✅ `min_dte`/`sec_min_dte` propagados do QQQ para NQ_NDX

### Indicadores NinjaTrader
- RT_GammaLevels_Local lê de: `D:\SPECT\RTI-Local\NQ_NDX.csv`
- RTOptionsSentiment_Local lê de: HTTP `http://127.0.0.1:8081` (não CSV)

## Problemas NÃO resolvidos

### 1. Cálculos não batem com API original
Comparação com captura real (D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\):
- **agg_call_dex**: nossos -22946 vs API -1079 (21x maior)
- **net_dex**: nossos 457455 vs API 102 (4485x maior) — net_dex usa volume, API usa OI
- **zvanna**: nossos 82536 vs API -241 (342x maior)
- **zcharm**: nossos 8352 vs API -26 (321x maior)
- **gexoflow**: nossos 18 vs API 0.01 (1800x maior)
- **zgr**: nossos 18 vs API 268 (ordem similar ✅)
- **zero_gamma**: nossos 28786 vs API 28997 (-0.7% ✅)
- **mpos_vol**: nossos 29014 vs API 29073 (-0.2% ✅)

### 2. Flows com escala incorreta
FlowCalculator produz segunda derivada (gexoflow = zgr_t - zgr_{t-1}) muito volátil.
API retorna flows próximos de zero (-3 a 3). Nossos valores variam de -500 a +500.

### 3. Strikes não aparecem nas laterais do gráfico
RT Ladder mostra "strikes list is null for source=Gamma".
chain_strikes estão no HTTP mas RT Ladder não encontra.

### 4. Campos estáticos
`z_mlgamma=28808.5`, `z_msgamma=28438.1` não mudam entre ciclos.
São strikes QQQ fixos (700 e 691 × 41.155). API retorna valores dinâmicos.

## Requer engenharia reversa da API
Para matching exato, precisa analisar as capturas em:
`D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\`

Campos que a API tem e nosso servidor NÃO tem:
- `greeks_majors` (tabela)
- `chain_levels` (tabela)

## Próximos passos sugeridos
1. Debugar FlowCalculator: escala dos flows vs API
2. net_dex: mudar de volume para OI (igual agg_dex)
3. chain_strikes: verificar por que RT Ladder não encontra
4. Comparar captura vs servidor no MESMO instante

## Arquivos importantes
- Servidor: `D:\SPECT\RTI-Local\novo-servidor\cboe_server_v2.py`
- SPEC: `D:\SPECT\RTI-Local\Projeto new server\SPEC (4).md`
- Indicador Gamma: `C:\Users\spect\Documents\NinjaTrader 8\bin\Custom\Indicators\RT_GammaLevels_Local.cs`
- Indicador Sentiment: `C:\Users\spect\Documents\NinjaTrader 8\bin\Custom\Indicators\RT_OptionsSentiment_Local.cs`
- Indicador Original: `C:\Users\spect\Documents\NinjaTrader 8\bin\Custom\Indicators\RetailTraderPointV3_Local.cs`
- Capturas: `D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captures\`
- [[projeto-novo-servidor]]
