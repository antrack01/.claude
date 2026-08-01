export const meta = {
  name: "reconstruir-servidor",
  description: "Reconstruir cboe_server_v2.py apos corrupcao",
  phases: [
    { title: "Reconstruir" },
    { title: "Verificar" }
  ]
}

const BASE_DIR = "D:\\SPECT\\RTI-Local\\novo-servidor"

phase("Reconstruir")

// Agent 1: Headers, imports, constants, helpers, fetch/prepare, calculations
const part1 = await agent(`
Write file ${BASE_DIR}\\cboe_server_v2.py with these sections:

1. HEADER DOCSTRING:
"""
cboe_server_v2.py — Novo Servidor RTI-Local (reescrito)
Workstation: SPECT | Data: 17/Jul/2026 | Versão: 3.0
Replica localmente o contrato da API GexBot usando OpenBB CBOE.
"""

2. IMPORTS: argparse, csv, json, logging, math, os, sys, threading, time, datetime, http.server, urllib.parse, numpy as np, pandas as pd

3. CONSTANTS:
CONTRACT_MULT=1.0, NET_GEX_MULT=1.0, PERCENTIL_LIQ=0.20, PUTS_NEGATIVE_SIGN=True, MAX_CSV_ROWS=25000, DEFAULT_REFRESH=60, RATIO_NDX_QQQ_FALLBACK=41.3562, USE_QQQ_PROXY=True, CSV_DIR=r"D:\SPECT\RTI-Local", DEFAULT_PORT=8081

4. HELPER FUNCTIONS:
- _norm_pdf(x): math.exp(-0.5*x*x)/math.sqrt(2*math.pi)
- _zero_cross_x(xs, ys): linear interpolation of zero crossing, returns (x, crossed)
- _next_id(): thread-safe counter starting at 10000000
- _empty_result(): returns dict with all fields = 0.0

5. fetch_cboe_chain(symbol: str) -> tuple[pd.DataFrame, float]:
   Uses obb.derivatives.options.chains(symbol=symbol, provider="cboe")
   Returns df_raw from result.to_df(), spot from underlying_price column

6. prepare_chain(df_raw, spot) -> pd.DataFrame:
   Pivot by option_type, create call/put columns for gamma, delta, oi, vol, iv
   Keep only rows with both call and put data
   Add dte column from expiration date
   Return ~6000 rows with columns: strike, expiration, dte, call_gamma, put_gamma, call_delta, put_delta, call_oi, put_oi, call_vol, put_vol, call_iv, put_iv

7. calc_walls(df, spot=None) -> dict:
   Group by strike, calculate call_gex/put_gex = gamma * oi * spot * 0.01
   Same for call_gex_v/put_gex_v = gamma * vol * spot * 0.01
   Return CALL_WALL_OI, PUT_WALL_OI, CALL_WALL_VOL, PUT_WALL_VOL, zero_mcall, zero_mput, mpos_oi, mneg_oi

8. calc_gex_curve_levels(df, spot_ref) -> dict:
   Group by strike, calculate net_gex by OI and volume
   Find gamma_flip_dinamico via cumsum of net_gex
   Find major_pos_vol/major_neg_vol (max/min net_gex strikes)
   Return dict with all levels

9. calc_structural_levels(df, spot_ref) -> dict:
   Group by strike, include BOTH oi-based AND volume-based columns
   call_gex_v/put_gex_v = gamma * vol * spot * 0.01 (VOLUME-BASED)
   Filter strikes within ±15% of spot, apply PERCENTIL_LIQ liquidity filter
   zero_gamma uses volume-based net_gex (call_gex_v - put_gex_v), not OI
   Return zero_gamma, GAMMA FLIP ESTRUTURAL, DELTA FLIP OI

10. calc_gex_levels(df, spot, dte_filter=None) -> dict:
    Wrapper calling calc_walls, calc_gex_curve_levels, calc_structural_levels
    zero_gamma: structural -> dinâmico -> walls fallback
    Group by strike, build per-strike arrays, find z_mlgamma/z_msgamma, net_gex_vol
    Return full dict

11. calc_dex_levels(df, spot, dte_filter=0) -> dict:
    agg_call_dex/agg_put_dex = Σ(delta * oi)
    net_dex = Σ(call_vol * delta * 100) + Σ(put_vol * delta * 100) (volume-based)
    Also calculate net_call_dex, net_put_dex
    Return dict with all DEX fields

12. calc_overnight_levels(df, spot) -> dict:
    Same as above but for ALL DTEs (not just 0DTE)
    Return o_mlgamma, o_msgamma, one_mcall, one_mput, one_agg_dex, etc.

Write ALL these sections now. Use consistent formatting: 4-space indentation, type hints where clear, log statements for key operations.
`, {label: "part1-base", phase: "Reconstruir"})

const part2 = await agent(`
Append to ${BASE_DIR}\\cboe_server_v2.py (continue from where part1 left off):

13. class FlowCalculator:
    __init__: reset all _prev and _smooth state
    MAX_VALID_GAP_SECONDS = 300, EMA_ALPHA = 0.10, CONTRACT_MULT = 100
    GEXOFLOW_SCALE = 1.0/176000.0, DEXOFLOW_SCALE = 1.0/37300.0
    reset(): clear all _prev and _smooth state (including _prev_stk for imbalance)
    
    _calc_exposures(df, spot) -> dict:
        gamma_exp = Σ(call_γ*oi*spot*0.01) - Σ(put_γ*oi*spot*0.01)
        vanna_exp = Σ(sign × φ(d1) × d2 × oi) — VEX IV collapse formula
        dex_exp = Σ(call_δ*oi) + Σ(put_δ*oi)
        Return gamma_exp, vanna_exp, dex_exp
    
    update(df, spot, df_raw=None) -> dict:
        First cycle: save state, init _prev_stk, return zeros
        Subsequent: calculate zgr/ogr/zcvr/ocvr as gamma/vanna delta between cycles
        Apply EMA smoothing
        Call _calc_imbalance_gexoflow and _calc_imbalance_dexoflow
        Return dict with zgr, ogr, zcvr, ocvr, gexoflow, one_gexoflow, dexoflow, one_dexoflow, cvroflow, one_cvroflow
    
    _classify_stk_side(row): classify trade as buy/sell based on bid/ask/last
    _calc_imbalance_gexoflow(df_raw, spot): volume imbalance based GEX flow
    _calc_imbalance_dexoflow(df_raw, spot): volume imbalance based DEX flow

14. calc_second_order_greeks(df, spot, r=0.05) -> dict:
    Calculate VEX = φ(d1) * d2 (IV collapse) and charm = -γ * d2 / (2*sqrt(T))
    Separate 0DTE (zvanna, zcharm) and all-DTE (ovanna, ocharm)
    Return dict with all 4 values

15. build_chain_strikes(df, spot, period, chain_type, ...) -> dict:
    Build per-strike array [strike, net_gex_oi, net_gex_vol, [call_gex, put_gex, call_dex, put_dex, net_dex], ...]
    Return dict with id, timestamp, ticker, chain_type, period, spot, zero_gamma, etc.

16. build_greeks_strikes(df, spot, greek_type, period, ...) -> dict:
    CRITICAL: maj_pos and maj_neg must be STRIKES (not greek values!)
    Group by strike, find the STRIKE of max/min net value for each greek type
    For delta: call_delta+put_delta; gamma: call_gamma+put_gamma; vanna/charm via BS
    Track strike at max/min, not the value itself
    Return dict with major_positive=STRIKE, major_negative=STRIKE
    major_long_gamma/ major_short_gamma = strike of max call_gamma / min put_gamma

17. build_greeks_majors(gs_list) -> list[dict]:
    Aggregate major_positive/major_negative from greeks_strikes by type/period

18. build_chain_levels(cs_list) -> list[dict]:
    Extract top 5 pos/neg strikes from chain_strikes strikes_json

Write ALL these classes and functions now.
`, {label: "part2-classes", phase: "Reconstruir"})

const part3 = await agent(`
Append to ${BASE_DIR}\\cboe_server_v2.py (continue from part2):

19. get_nq_ratio(spot_qqq) -> tuple[float, float]:
    Return RATIO_NDX_QQQ_FALLBACK and nq_spot = spot_qqq * ratio

20. scale_levels_to_nq(levels_qqq, spot_qqq, ratio) -> dict:
    Scale PRICE_FIELDS * ratio, DEX_FIELDS * 0.2 * ratio, GEX_FIELDS * ratio

21. _scale_chain_strikes_nq(cs, ratio) -> dict:
    Scale strikes_json strikes * ratio

22. _scale_greeks_strikes_nq(gs, ratio) -> dict:
    Scale major_positive/major_negative * ratio

23. write_csv(ticker_id, levels, flow, spot_out, df_raw, greeks) -> None:
    Build 52-field CSV row, write to {ticker_id.lower()}.csv
    Anti-duplicate via _written_ts_cache
    Fields: id, timestamp, datetime, date, ticker, spot, z_mlgamma, z_msgamma, o_mlgamma, o_msgamma, zero_mcall, zero_mput, one_mcall, one_mput, zcvr, ocvr, zgr, ogr, zvanna, ovanna, zcharm, ocharm, agg_dex, one_agg_dex, agg_call_dex, one_agg_call_dex, agg_put_dex, one_agg_put_dex, net_dex, one_net_dex, net_call_dex, one_net_call_dex, net_put_dex, one_net_put_dex, dexoflow, one_dexoflow, gexoflow, one_gexoflow, cvroflow, one_cvroflow, min_dte, sec_min_dte, zero_gamma, mpos_vol, mpos_oi, mneg_vol, mneg_oi, net_gex_vol, state_zero_gamma, state_mpos_vol, state_mneg_vol, state_net_gex_vol

24. update_dataset(ticker_id, of_data, cm_data, sm_data, cs_data=None, gs_data=None, gm_data=None, cl_data=None) -> None
    Append data to global dataset dict with data_lock

25. validate_output(ticker_id, levels, spot) -> None:
    Check for missing/zero values, log warnings

26. fetch_and_write() -> None:
    Global dataset, _qqq_cache, FlowCalculator
    Loop every 60s:
      a. Fetch QQQ chain, prepare, calc dex/gex/overnight/flow/greeks
      b. Write QQQ CSV, build chain_strikes/greeks_strikes
      c. Update dataset, cache
      d. Scale levels to NQ using get_nq_ratio + scale_levels_to_nq
      e. Scale flow and greeks by ratio
      f. Write NQ CSV, build chain_strikes/greeks_strikes (using _scale_ functions)
      g. IMPORTANT: NQ flow/greeks are QQQ values SCALED by ratio (NOT fetched separately)
      h. Update NQ dataset

27. HTTP Request Handler class (BaseHTTPRequestHandler):
    Handle /indicator-api endpoints for validate, data, poll, reload
    data: filter by ticker, tables, last=N
    poll: return new records since since_ts

28. main():
    Parse args (--port, --refresh)
    Pre-load CSV data into dataset
    Start fetch_and_write thread
    Start HTTP server

29. if __name__ == "__main__": main()

IMPORTANT FORMATTING RULES:
- 4-space indentation throughout
- All strings with " (double quotes) 
- f-strings for formatted strings
- Logging with log.info/warning/error
- All function signatures must have type hints
- Use global data_lock for thread safety
- Use global dataset dict for in-memory data
- All CSV writing uses _written_ts_cache for dedup
`, {label: "part3-final", phase: "Reconstruir"})

phase("Verificar")

// Verify
const check = await agent(`Check that ${BASE_DIR}\\cboe_server_v2.py exists and is valid Python:
1. Check file exists and has reasonable size (>100KB, <500KB)
2. Check it compiles: python -c "import py_compile; py_compile.compile('${BASE_DIR}\\cboe_server_v2.py', doraise=True)"
3. Count lines
4. Verify key functions exist: fetch_cboe_chain, prepare_chain, calc_gex_levels, calc_dex_levels, FlowCalculator, build_greeks_strikes, scale_levels_to_nq, write_csv, fetch_and_write, main
`, {label: "verify", phase: "Verificar"})

return { ok: true, lines: check?.toString() || "" }
