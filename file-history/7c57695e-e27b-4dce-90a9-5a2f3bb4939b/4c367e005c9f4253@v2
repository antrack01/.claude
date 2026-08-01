$ErrorActionPreference = 'Stop'

$arquivos = @(
    'D:\SPECT\Wireshark-4.6.6-x64.exe',
    'D:\SPECT\dnSpy-net-win64.zip',
    'D:\SPECT\mitmproxy-12.2.3-windows-x86_64-installer.exe',
    'D:\SPECT\ghidra-master.zip'
)

$totalBytes = 0
$removidos = @()
$falhas = @()

foreach ($a in $arquivos) {
    if (Test-Path -LiteralPath $a) {
        $sz = (Get-Item -LiteralPath $a).Length
        try {
            Remove-Item -LiteralPath $a -Force
            $totalBytes += $sz
            $removidos += [PSCustomObject]@{ File=$a; SizeMB=[math]::Round($sz/1MB,1) }
        } catch {
            $falhas += [PSCustomObject]@{ File=$a; Erro=$_.Exception.Message }
        }
    } else {
        Write-Host "Nao encontrado (ja removido?): $a"
    }
}

Write-Host '========================================================='
Write-Host 'ETAPA A concluida'
Write-Host '========================================================='
if ($removidos) {
    Write-Host 'Removidos:'
    $removidos | ForEach-Object { Write-Host ("  {0,7} MB  {1}" -f $_.SizeMB, $_.File) }
    Write-Host ("TOTAL liberado: {0} MB ({1} GB)" -f [math]::Round($totalBytes/1MB,1), [math]::Round($totalBytes/1GB,2))
}
if ($falhas) {
    Write-Host 'Falhas:'
    $falhas | ForEach-Object { Write-Host ("  {0}  -> {1}" -f $_.File, $_.Erro) }
}
