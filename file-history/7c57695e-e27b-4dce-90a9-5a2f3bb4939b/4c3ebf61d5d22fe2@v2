$ErrorActionPreference = 'SilentlyContinue'

Write-Host '=== gexbot-indicator: amostra de nomes ==='
$ind = Get-ChildItem 'D:\SPECT\capturas-api\gexbot-indicator' -Force -File | Sort-Object Length -Descending
Write-Host "Total: $($ind.Count) arquivos"
$ind | Select-Object -First 15 | ForEach-Object { Write-Host ("  {0,-50} {1,8} MB" -f $_.Name, [math]::Round($_.Length/1MB,2)) }

$pagina = $ind | Select-Object -Skip 15 -First 15
$pagina | ForEach-Object { Write-Host ("  {0,-50} {1,8} MB" -f $_.Name, [math]::Round($_.Length/1MB,2)) }

Write-Host ''
Write-Host '=== gexbot-orig: ha subdiretorios ou so arquivos soltos? ==='
$origItens = Get-ChildItem 'D:\SPECT\capturas-api\gexbot-orig' -Force
$dirs = $origItens | Where-Object { $_.PSIsContainer }
$files = $origItens | Where-Object { -not $_.PSIsContainer }
Write-Host "Diretorios: $($dirs.Count)  Arquivos soltos: $($files.Count)"
if ($dirs) {
    $dirs | ForEach-Object { Write-Host "  $($_.Name)" }
}
# Checar se gexbot-orig tem os mesmos nomes que GBX-ORIGIN-V3\Origin
Write-Host ''
Write-Host '=== Comparando gexbot-orig x GBX-ORIGIN-V3\Origin ==='
$origFiles = Get-ChildItem 'D:\SPECT\capturas-api\gexbot-orig' -Force -File | Group-Object Name
$gbxFiles = Get-ChildItem 'D:\SPECT\GBX-ORIGIN-V3\Origin' -Force -File | Group-Object Name
$totalComum = 0; $totalBytes = 0
foreach ($n in $origFiles.Keys) {
    if ($gbxFiles.Contains($n)) {
        $totalComum++
        $totalBytes += $origFiles[$n].Group[0].Length
    }
}
Write-Host ("Nomes comuns: {0} de {1} origFiles = {2} MB" -f $totalComum, $origFiles.Count, [math]::Round($totalBytes/1MB,1))