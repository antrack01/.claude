$ErrorActionPreference = 'SilentlyContinue'

$raiz = 'D:\SPECT\capturas-api\gexbot-api'

Write-Host '=== Decomposicao dos arquivos soltos na RAIZ gexbot-api ==='
$soltos = Get-ChildItem $raiz -Force -File
# Agrupa por prefixo de padrao
$novoApi      = @()  # api_<epoch>_<hash>.json   (captura atual)
$apiResponse  = @()  # api_response_<epoch>_<n>.json (duplicados de json_extraidos)
$outros       = @()
foreach ($f in $soltos) {
    if ($f.Name -match '^api_\d+_[0-9a-f]+(_\d+)?\.json$') { $novoApi += $f }
    elseif ($f.Name -match '^api_response_\d+_.+\.json$')  { $apiResponse += $f }
    else { $outros += $f }
}
function S($arr){ [math]::Round((($arr | Measure-Object Length -Sum).Sum)/1MB,1) }
Write-Host ("  api_<epoch>_<hash>       (NOVO, captura atual): {0} arq  {1} MB" -f $novoApi.Count, (S $novoApi))
Write-Host ("  api_response_<epoch>_n   (DUP de json_extraidos): {0} arq  {1} MB" -f $apiResponse.Count, (S $apiResponse))
Write-Host ("  outros {0} arq  {1} MB" -f $outros.Count, (S $outros))
$outros | ForEach-Object { Write-Host "    $($_.Name)  $([math]::Round($_.Length/1MB,1)) MB" }

# Epoch do mais antigo novo e mais recente antigo, p/ confirmar separacao temporal
if ($novoApi) {
    $epNovo = ($novoApi | ForEach-Object { [int64]($_.BaseName -replace '^api_(\d+)_.*','$1') } | Measure-Object -Min).Min
    Write-Host ("  NOVO: epoch min = {0} ({1})" -f $epNovo, ([DateTimeOffset]::FromUnixTimeSeconds($epNovo).LocalDateTime))
}
if ($apiResponse) {
    $epOld = ($apiResponse | ForEach-Object { [int64]($_.BaseName -replace '^api_response_(\d+)_.*','$1') } | Measure-Object -Max).Max
    Write-Host ("  ANTIGO: epoch max = {0} ({1})" -f $epOld, ([DateTimeOffset]::FromUnixTimeSeconds($epOld).LocalDateTime))
}
