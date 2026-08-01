---
name: sessao-24jul2026-ntdataexporter
description: "Sessão 24/Jul noite — patch NTDataExporter: reflexão em indicadores NT8, leitura RTI+Originais, comparação multi-chart, screenshot stub"
metadata:
  type: session_resume
  date: 2026-07-24
  session_hours: "22:00-23:45 BRT"
---

# Sessão 24/Jul noite — Patch NTDataExporter: Leitura por Reflexão

## Contexto
O `NTDataExporter.cs` (Strategy NT8) escrevia `chart_data.json` lendo um CSV do servidor RTI. Essa arquitetura tinha latência de arquivo (~2s), duplicação de dados, e não permitia ler os valores que os indicadores RTI já tinham em memória.

## Objetivo
Fazer o NTDataExporter ler os 3 indicadores do gráfico NT8 **diretamente via reflexão** — eliminando o CSV e permitindo comparação em tempo real entre indicadores RTI vs Originais.

## O Setup do Gráfico

| Indicador | Instâncias | Painel | Ticker |
|-----------|:----------:|:------:|--------|
| **RetailTraderPointV3_Local** | **2** | Principal (preço) | NQ_NDX + QQQ |
| **RT_OptionsSentiment_Local** | 1 | Separado (inferior) | NQ_NDX |

## Arquitetura Final

```
NTDataExporter (Strategy no chart)
  │
  ├─ ChartControl.ChartPanels[i].ChartObjects
  │     └─ chartObj.GetType().GetProperty("NinjaScript") ?? chartObj
  │           └─ Busca campo por TIPO: GammaLevelRecordV3 | GammaLevelRecordV3_Local
  │                 └─ ReadPropDouble(latestData, "ZeroGamma") etc.
  │
  ├─ ExportRTIData() → JSON com levels.NQ_NDX, levels.QQQ, sentiment
  ├─ ExportScreenshotData() → stub (fase 2)
  └─ Escreve chart_data_{ChartLabel}.json
```

## Correções Aplicadas

### 1. Null-conditional operator `?.` (C# 6) não suportado
- **Erro**: CS1525, CS1003
- **Solução**: `chartObj?.NinjaScript` → `chartObj != null ? chartObj.NinjaScript : null`
- **Impacto**: Compilação no NinjaScript Editor do NT8

### 2. Pattern matching `is double d` (C# 7) não suportado
- **Erro**: CS1525, CS1003
- **Solução**: `if (val is double d)` → `if (val is double) return (double)val;`
- **Impacto**: Compilação

### 3. `ChartObject.NinjaScript` não é propriedade pública (NT8 versão específica)
- **Erro**: CS1061
- **Solução**: `chartObj.GetType().GetProperty("NinjaScript", BindingFlags.Public | BindingFlags.Instance)`
- **Impacto**: Acesso por reflexão em vez de compilação direta

### 4. `foreach (ChartObject obj in panel.ChartObjects)` quebra com tipos mistos
- **Erro**: InvalidCastException runtime — TDUInitialBalance não é ChartObject
- **Solução**: `foreach (var chartObj in panel.ChartObjects)` + null check
- **Impacto**: Runtime estável

### 5. Nomes de campo `latestData` não existem nos originais
- **Solução**: Buscar campo pelo TIPO (`GammaLevelRecordV3` ou `GammaLevelRecordV3_Local`) em vez do nome
- **Impacto**: Funciona com RetailTraderPointV3 e RetailTraderPointV3_Local

### 6. `GetScreenshot` não disponível nesta versão NT8
- **Erro**: CS1061 — ChartControl não tem GetScreenshot
- **Solução**: Removido, stub "not available", planejado para fase 2 (AddOn)
- **Impacto**: Screenshot será implementado quando migrar para AddOn

### 7. JSON inválido — trailing comma no último campo
- **Erro**: JSON parse error no server.js
- **Solução**: Remover vírgula após `positions[]` e `screenshot`
- **Impacto**: Server.js consegue ler os arquivos

## Estrutura do JSON de Saída

```json
{
  "chartLabel": "rti",
  "timestamp": "2026-07-24T23:33:49",
  "symbol": "NQ",
  "ohlcv": [...],
  "indicators": { "EMA_9": ..., "EMA_20": ... },
  "rti": {
    "levels": {
      "NQ_NDX": { "spot": 28128.34, "zero_gamma": 28265.73, "mpos_vol": 28517.84, ... },
      "QQQ": { "spot": 683.9, "zero_gamma": 683.9, "mpos_vol": 690, ... }
    },
    "sentiment": { "zgr": 0, "ogr": 0, ... },
    "meta": {
      "source": "reflection",
      "indicatorsFound": { "nqLevels": true, "qqqLevels": true, "sentiment": true },
      "chartObjects": "Panel0: RetailTraderPointV3_Local(...) ...",
      "timestamp": "..."
    }
  },
  "account": { ... },
  "positions": [...],
  "screenshot": "not available"
}
```

## Endpoints Criados/Atualizados

| Endpoint | Descrição |
|----------|-----------|
| `GET /api/rti` | Dados RTI do último chart que escreveu |
| `GET /api/rti/gamma` | Levels NQ_NDX |
| `GET /api/rti/sentiment` | Sentiment |
| `GET /api/compare` | **Novo** — RTI vs Original lado a lado |
| `GET /api/health` | **Atualizado** — mostra status de ambos charts |
| `GET /api/screenshot` | Stub (not available) |

## Como Usar

1. Compilar NTDataExporter.cs no NinjaScript Editor
2. Adicionar ao chart com os indicadores RTI
3. Configurar propriedade `ChartLabel = "rti"` (ou "orig")
4. Repetir para o segundo chart com label diferente
5. Iniciar server.js: `node D:\SPECT\tools\nt-data-exporter\server.js`
6. Comparar: `curl http://localhost:7890/api/compare`

## Lições Aprendidas
1. NT8 NinjaScript compiler não suporta C# 6+ (sem `?.`, sem pattern matching)
2. `ChartObjects` pode conter tipos que não são ChartObject (TDUInitialBalance)
3. `ChartObject.NinjaScript` não é público em todas versões do NT8
4. Indicadores e seus ChartObject wrappers podem ser o mesmo objeto
5. Buscar campo por tipo (`GammaLevelRecordV3`) é mais robusto que por nome
6. Arquivos de saída precisam de ChartLabel para suportar múltiplos charts

## Pendências
- Screenshot via GetScreenshot (fase 2 — AddOn)
- Server.js cache: atualmente só lê na primeira requisição, cache de 500ms
- Auto-refresh do server.js quando arquivos mudam (watch)
- Sentiment dos originais (RetailTraderOptionsVolumeV3) — tipo do record ainda não identificado

## Sessões Relacionadas
- [[sessao-24jul2026-noite]] — Sessão anterior (24/Jul noite — ajustes ladder)
- [[startup-guide]] — Guia de startup (atualizado com NTDataExporter)
- [[nt-bridge-spot-futuro]] — Pendência original de bridge NT8
