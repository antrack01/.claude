$ErrorActionPreference = 'Stop'

$raiz = 'D:\SPECT\capturas-api\gexbot-api'
$dest = 'D:\SPECT\capturas-api\_dup_para_confirmar'

# Revalida rapidamente antes de mover: todos os api_response_* da raiz tem copia identica em json_extraidos
$extr = Get-ChildItem (Join-Path $raiz 'json_extraidos') -Force -File
$extrByName = @{}
foreach ($e in $extr) { if ($e.Name -match '^[0-9a-f]+_(.+)$') { $extrByName[$matches[1]] = $e } }

$alvos = Get-ChildItem $raiz -Force -File | Where-Object { $_.Name -match '^api_response_' }
Write-Host "Alvos (api_response_* na raiz): $($alvos.Count)"

$seguros = 0; $inseguros = @()
foreach ($r in $alvos) {
    if ($extrByName.ContainsKey($r.Name) -and $extrByName[$r.Name].Length -eq $r.Length) {
        $seguros++
    } else {
        $inseguros += $r.Name
    }
}
Write-Host "Confirmados seguros (nome+tamanho identicos em json_extraidos): $seguros"
if ($inseguros.Count -gt 0) {
    Write-Host "INSEGUROS (nao mover): $($inseguros.Count)"; $inseguros | ForEach-Object { Write-Host "  $_" }
    Write-Host "Abortando por seguranca."; exit 1
}

# Move para pasta de quarentena (nao apaga)
if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Path $dest | Out-Null }
$moved = 0; $movedBytes = 0
foreach ($r in $alvos) {
    Move-Item -LiteralPath $r.FullName -Destination (Join-Path $dest $r.Name) -Force
    $moved++; $movedBytes += $r.Length
}
Write-Host "========================================================="
Write-Host "Movidos para quarentena: $moved arquivos = $([math]::Round($movedBytes/1MB,1)) MB"
Write-Host "Pasta: $dest"
Write-Host "Conteudo da raiz gexbot-api agora:"
Get-ChildItem $raiz -Force | Group-Object { if ($_.PSIsContainer){'dir'} else {'file'} } |
    ForEach-Object { Write-Host "  $($_.Name): $($_.Count)" }
Write-Host ""
Write-Host "Para CONFIRMAR a remocao definitiva, rode o segundo script."
