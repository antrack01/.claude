---
name: indicadores-originais-intocaveis
description: Indicadores NinjaTrader originais que NÃO podem ser modificados sem autorização explícita
metadata: 
  node_type: memory
  type: project
  originSessionId: 25b53377-5b58-4226-9fbe-f41b518d88ec
---

## ⛔ Indicadores Originais — PROIBIDO ALTERAR SEM AUTORIZAÇÃO

Estes indicadores NinjaTrader funcionam diretamente com a API real do GexBot via DLL compilada (`RetailTraderIndicatorsNINJA3.dll` em `bin/Custom/`). Não podem ser alterados, decompilados, ou substituídos por versões .cs sob nenhuma circunstância sem autorização explícita do usuário.

### Lista de arquivos intocáveis:

1. **`RT_OptionsSentiment_Local.cs`** — options sentiment original, funcionando com a API via DLL
2. **`RT_GammaLevels_Local.cs`** — gamma levels original, funcionando
3. **`RetailTraderOptionsVolumeV3.cs`** — V3 options sentiment, fornecido pelo `RetailTraderIndicatorsNINJA3.dll`. NÃO criar/decompilar versão .cs que substitua o DLL

### DLL fonte:
- `bin/Custom/RetailTraderIndicatorsNINJA3.dll` (241KB, 7/Jul)
- Original em: `D:\SPECT\ANÁLISES\ANALISE GAMMA\Project Gamma\RT V3\RetailTraderIndicatorsNINJA3.dll`

### Causa do problema anterior:
Decompilar o DLL para .cs e compilar no NinjaTrader faz o .cs SOBRESCREVER a classe do DLL, quebrando a conexão com a API (decompilação imperfeita corrompeu a lógica de licenciamento e comunicação).

### Regra:
- **Sempre verificar** antes de modificar qualquer arquivo na pasta `bin/Custom/Indicators/`
- Arquivos originais (com data anterior à sessão atual) não devem ser tocados
- Qualquer alteração proposta deve ser confirmada primeiro

**Why:** Na sessão de 17/Jul/2026, a decompilação do `RetailTraderOptionsVolumeV3.cs` sobrescreveu a classe do DLL e quebrou a conexão com a API. Só foi resolvido após limpar o cache compilado (`NinjaTrader.Custom.dll`) e remover os .cs conflitantes.

**How to apply:** Ao trabalhar com indicadores NinjaTrader, verificar se o arquivo .cs corresponde a um DLL existente. Se houver DLL, o .cs NÃO pode definir a mesma classe.
