# Plano — Continuação Segunda-Feira (Mercado Aberto)

## Ordem de execução (NÃO PULAR)

### Fase A — Validação R3+R5 ao vivo (2h)
1. **Ligar v4 na 8082** (`python cboe_server_v4.py --refresh 60`)
   - Verificar startup (`Servidor HTTP em http://127.0.0.1:8082`)
   - Confirmar poll endpoint retorna dados (`curl /indicator-api?action=data&tables=orderflow`)
2. **Capturar chain ao vivo simultânea** (rodar `captura_dupla.py` ou script captura_continua)
   - Mínimo 30 minutos de captura pareada (v4 + API) de hora cheia
3. **Rodar `tools/test_sinal.py` 2026-07-28** (ou data do dia)
   - Verificar `ovanna` sp_dir (deve ≈0.79, confirmando R3)
   - Verificar `zcharm` sp_dir e magnitude (R5 deve manter range [-89,+12])
4. **Rodar `tools/validar_v4.py`** (data do dia)
   - Confirmar `ovanna` sp_v4 ≈0.79 e `ocvr` sp_v4 ≈0.69

> Se R3 falhar (ovanna sp_dir não atingir 0.70): **NÃO fazer rollback isolado**.
> Investigar se FLOW_SIGN=-1 ou cvroflow estão interferindo em ordem superior.
> Documentar e adiar mudança; R5 independente.

### Fase B — Recalibrar tabela de fatores (2h)
5. **Rodar `tools/regressao_por_campo.py`** com dados ao vivo
   - Confirmar se ogr pós-R3+R5 saiu de structural
   - Confirmar se ocharm/zvanna têm multiplicatividade (var<2)
6. **Atualizar `calibration_v4.json`** com:
   - Ganhos reais (substituir valores estimados)
   - NQ_NDX agg_dex recalibrado (R4) se dados mostrarem magnitude estável
7. **Atualizar `_sign_test_<date>.json`** e rodar `test_sinal.py`

### Fase C — Aplicar R1 (scale second-order) (1h)
8. **Se ocharm/zvanna** confirmados aligned/flipped pós-R3+R5:
   - Adicionar scale UP no `calibration_v4.json` (gain para ocharm, zvanna)
   - Verificar que `field_table.py` carrega e aplica corretamente
9. **Se R4 (agg_dex NQ)** confirmado como aligned:
   - Atualizar gain do agg_dex NQ no calibration_v4.json
   - Remover o `/113` fixo do `fetch_and_write:2924` (substituir por field_table.apply)

### Fase D — P4 completo (2h)
10. **Validação offline**: rodar `validar_v4.py` contra 23/Jul + 24/Jul + hoje
    - Critério: v4 err% < v3 err% para todos campos não-estruturais
11. **A/B NT8**: 
    - Conectar NT8 ladder no 8082 (v4); comparar com 8081 (v3.1)
    - Verificar ladder GEX/DEX/Gamma sem divergências visuais
    - Verificar sentiment window (zgr/ogr/ocvr) sem divergências de sinal
12. **Se TUDO OK**: 
    - Promover v4 para `main` com `git merge calibration/v4`
    - Deixar v3 como fallback (git tag v3.1)

### Fase E — Investigação R6 (longo prazo)
13. **ogr zero-cross**: com dados ao vivo, diagnosticar os ~17% de snaps onde nosso ogr inverte sinal vs API. Investigar se:
    - Convenção dealer pura (R3 nos caminhos de gamma também?) resolve
    - Ou outliers vêm de 0DTE com poucos strikes
14. **ogr outliers**: diagnosticar os 6% de snaps onde nosso ogr explode [−4000, −1100]. Provável: 0DTE day-of-expiry com gamma digital.
15. **QQQ calibration**: a API não serviu QQQ no dataset 24/Jul; decisão: manter fatores legados `/9`/`/113` para QQQ até capturarmos dados pareados.

## 🔴 Regras estabelecidas (NUNCA reverter)

| Regra | Evidência |
|---|---|
| R3 ativo: vanna call=+1/put=-1 | ovanna sp 0.21→0.79 offline |
| R5 ativo: charm = −γ·d2·OI/(2·T) | zcharm 8398→−46.8, range API [-89,+12] |
| NUNCA S² puro | S² daria 10⁶× fora; magnitude atual ≈1.5× |
| NUNCA flip universal de sinal | 20 campos aligned sp=1.00 seriam afetados |
| NUNCA re-calibrar /9,/113 para QQQ sem dados pareados QQQ | API não serviu QQQ no dataset disponível |
| NUNCA tocar em cboe_server_v3.py em main sem validação ao vivo | Sessão de sábado foi offline |

## Arquivos críticos
- `D:\SPECT\RTI-Local\novo-servidor\barchart_integration\cboe_server_v3.py` — servidor (alterado: R5 + R3)
- `D:\SPECT\RTI-Local\novo-servidor\barchart_integration\field_table.py` — runtime loader (novo)
- `D:\SPECT\RTI-Local\novo-servidor\barchart_integration\calibration_v4.json` — tabela de fatores (novo, draft)
- `D:\SPECT\RTI-Local\novo-servidor\barchart_integration\cboe_server_v4.py` — entry point 8082 (novo)
- `D:\SPECT\RTI-Local\novo-servidor\tools\pair_captures.py` — pareamento (novo)
- `D:\SPECT\RTI-Local\novo-servidor\tools\regressao_por_campo.py` — regressão (novo)
- `D:\SPECT\RTI-Local\novo-servidor\tools\test_sinal.py` — teste sinal (novo)
- `D:\SPECT\RTI-Local\novo-servidor\tools\validar_v4.py` — validação (novo)
- `D:\SPECT\segundo-cerebro\memory\projects\api-gexbot-referencia.md` — contrato API (atualizado)
- `D:\SPECT\segundo-cerebro\memory\sessions\sessao-25jul2026-calibracao.md` — sessão mestra
- `D:\SPECT\GBX-ORIGIN-V3\proxy_dumps\captura_continua\2026-07-24\` — 856 pares pareados
