# Plano: Otimização de Processos Python + Prevenção de Zumbis

## Contexto

O servidor `cboe_server_v2.py` acumulou **11 instâncias simultâneas** porque cada restart com
`python cboe_server_v2.py --refresh 60 > /tmp/server.log 2>&1 &` criava um novo processo sem
matar o anterior. Não havia PID file, lock de porta, ou script de parada — apenas o
`Iniciar Servidor RTI.bat` que roda `python cboe_server_v2.py`.

O CPU ficou em 100% com 11 servidores competindo (cada um ~500MB RAM, baixando CBOE a cada 60s).

**Decisão do usuário**: Manter servidor (1 instância) + captura contínua (1 instância). Nada removido.

---

## Fase 1: Scripts de Gerenciamento com PID File

### 1.1 `start_server.bat`

Local: `D:\SPECT\RTI-Local\novo-servidor\start_server.bat`

```batch
@echo off
title Servidor cboe_server_v2
cd /d "D:\SPECT\RTI-Local\novo-servidor"

set PIDFILE=.server.pid

:: Verifica se já está rodando
if exist "%PIDFILE%" (
    set /p EXISTING_PID=<"%PIDFILE%"
    tasklist /FI "PID eq %EXISTING_PID%" 2>nul | findstr /I "python.exe" >nul
    if not errorlevel 1 (
        echo [ERRO] Servidor ja rodando (PID %EXISTING_PID%)
        echo Use stop_server.bat para parar primeiro.
        timeout /t 5 /nobreak >nul
        exit /b 1
    ) else (
        :: PID file órfão — limpa
        del "%PIDFILE%"
    )
)

:: Inicia servidor em background
echo Iniciando cboe_server_v2...
start /B "" "D:\SPECT\tools\python\python.exe" cboe_server_v2.py --refresh 60 > /tmp/server.log 2>&1

:: Salva PID do novo processo
set NEW_PID=!ERRORLEVEL!
:: No Windows, start /B não expõe PID facilmente.
:: Alternativa: usar wmic para capturar o python mais recente
for /f "tokens=2 delims== " %%a in ('wmic process where "name='python.exe' and CommandLine like '%%cboe_server_v2%%'" get ProcessId /format:value 2^>nul') do (
    set NEW_PID=%%a
)
echo %NEW_PID% > "%PIDFILE%"
echo Servidor iniciado (PID %NEW_PID%)
echo Log: /tmp/server.log
```

**Nota**: O `start /B` no Windows não exporta o PID facilmente. Abaixo vai uma versão mais robusta usando `wmic` direto.

#### Versão Robusta (recomendada):

```batch
@echo off
title Servidor cboe_server_v2
cd /d "D:\SPECT\RTI-Local\novo-servidor"
set PIDFILE=.server.pid

:: Verifica PID file
if exist "%PIDFILE%" (
    set /p OLD=<"%PIDFILE%"
    tasklist /FI "PID eq %OLD%" 2>nul | findstr "python.exe" >nul
    if not errorlevel 1 (
        echo [ERRO] Servidor ja rodando (PID %OLD%). Use stop_server.bat.
        exit /b 1
    )
    del "%PIDFILE%"
)

:: Inicia
start /B "" "D:\SPECT\tools\python\python.exe" cboe_server_v2.py --refresh 60 > /tmp/server.log 2>&1

:: Aguarda processo iniciar
timeout /t 2 /nobreak >nul

:: Captura PID via wmic
for /f "skip=1 tokens=2" %%p in ('wmic path win32_process where "name='python.exe' and CommandLine like '%%cboe_server_v2%%'" get ProcessId 2^>nul') do (
    echo %%p > "%PIDFILE%"
    echo Servidor iniciado (PID %%p^)
    goto :done
)
:done
echo Log: /tmp/server.log
```

### 1.2 `stop_server.bat`

Local: `D:\SPECT\RTI-Local\novo-servidor\stop_server.bat`

```batch
@echo off
title Parar cboe_server_v2
cd /d "D:\SPECT\RTI-Local\novo-servidor"
set PIDFILE=.server.pid

if not exist "%PIDFILE%" (
    echo Nenhum servidor registrado (PID file nao encontrado).
    echo Tentando matar processos cboe_server_v2 por nome...
    taskkill /F /IM python.exe /FI "CommandLine like %%cboe_server_v2%%" 2>nul
    if errorlevel 1 echo Nenhum processo encontrado.
    exit /b 0
)

set /p PID=<"%PIDFILE%"
taskkill /F /PID %PID% 2>nul
if errorlevel 1 (
    echo Processo %PID% ja estava morto. Limpando PID file.
) else (
    echo Servidor (PID %PID%) finalizado.
)
del "%PIDFILE%" 2>nul
```

### 1.3 `status_server.bat`

Local: `D:\SPECT\RTI-Local\novo-servidor\status_server.bat`

```batch
@echo off
title Status Servidor
cd /d "D:\SPECT\RTI-Local\novo-servidor"
set PIDFILE=.server.pid

if not exist "%PIDFILE%" (
    echo [PARADO] Nenhum PID file encontrado.
    exit /b 0
)

set /p PID=<"%PIDFILE%"
tasklist /FI "PID eq %PID%" 2>nul | findstr "python.exe" >nul
if errorlevel 1 (
    echo [PARADO] PID %PID% nao esta mais rodando. PID file orfao.
    del "%PIDFILE%"
) else (
    echo [RODANDO] Servidor ativo (PID %PID%)
)
```

### 1.4 `restart_server.bat`

```batch
@echo off
call stop_server.bat
timeout /t 3 /nobreak >nul
call start_server.bat
```

### 1.5 Scripts para captura_continua

Mesmo padrão, com `CAPTURA_PIDFILE=.captura.pid` e comando:
```
python captura_continua.py --interval 60 --ate 17:00
```

Arquivos: `start_captura.bat`, `stop_captura.bat`, `status_captura.bat`

---

## Fase 2: Otimizações de Código (CPU)

### 3.1 Loop principal já é eficiente
- Servidor: `_reload_event.wait(60)` — bloqueio eficiente, sem busy-wait
- Captura: `time.sleep(60)` — CPU ~0% entre ciclos

### 3.2 Otimizações opcionais (baixa prioridade)
- Substituir `df.iterrows()` por `itertuples()` nos loops mais pesados do `cboe_server_v2.py`
  (Ex: linhas 1055, 1211, 1259, 1281-1490) — ganho modesto, ~2-3× mais rápido
- Adicionar `gc.collect()` após o ciclo de processamento se houver vazamento de memória
  (cada instância consumia ~500MB, o que é alto para um processo Python)

### 3.3 Impacto real
O problema NÃO era eficiência do código — era **11 instâncias**. Com 1 instância só,
o CPU deve ficar em ~5-10% durante os picos de processamento e ~0% no resto.

---

## Fase 4: Verificação

### 4.1 Status dos processos
```bash
wmic path win32_process where "name='python.exe'" get ProcessId,CommandLine
```

### 4.2 Confirmar servidor respondendo
```bash
curl "http://127.0.0.1:8081/indicator-api?action=validate"
```

### 4.3 Testar restart
```bash
call stop_server.bat
call start_server.bat
```

### 4.4 Confirmar porta única
```bash
netstat -ano | grep 8081
```

---

## Arquivos a Criar

| Arquivo | Conteúdo |
|---------|----------|
| `D:\SPECT\RTI-Local\novo-servidor\start_server.bat` | Start servidor com PID file |
| `D:\SPECT\RTI-Local\novo-servidor\stop_server.bat` | Stop servidor |
| `D:\SPECT\RTI-Local\novo-servidor\status_server.bat` | Status servidor |
| `D:\SPECT\RTI-Local\novo-servidor\restart_server.bat` | Restart servidor |
| `D:\SPECT\RTI-Local\novo-servidor\start_captura.bat` | Start captura |
| `D:\SPECT\RTI-Local\novo-servidor\stop_captura.bat` | Stop captura |
| `D:\SPECT\RTI-Local\novo-servidor\status_captura.bat` | Status captura |

**Nenhum arquivo existente será alterado ou removido.**

---

## Comandos de Operação (pós-implementação)

```bash
# Iniciar servidor
.\start_server.bat

# Parar servidor
.\stop_server.bat

# Ver status
.\status_server.bat

# Iniciar captura
.\start_captura.bat

# Ver logs
tail -f /tmp/server.log
```
