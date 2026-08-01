$logFile = "$env:TEMP\rtrader_install.log"
Write-Host "Running installer with logging to: $logFile"
Write-Host "This may take a moment..."

try {
    $proc = Start-Process -FilePath msiexec.exe -ArgumentList "/i `"C:\Users\spect\Documents\rtraderpro-Apex.msi`" /l*v `"$logFile`" /qn" -Wait -PassThru -NoNewWindow
    $exitCode = $proc.ExitCode
    Write-Host "Exit code: $exitCode"

    # Show the last 200 lines of the log
    if (Test-Path $logFile) {
        $content = Get-Content $logFile -Tail 200
        Write-Host "`n=== LAST 200 LINES OF INSTALL LOG ==="
        foreach ($line in $content) {
            Write-Host $line
        }
    }
} catch {
    Write-Host "Error: $_"
}
